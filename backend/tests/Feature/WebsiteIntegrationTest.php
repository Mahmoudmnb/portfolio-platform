<?php

namespace Tests\Feature;

use App\Jobs\ProcessMedia;
use App\Models\Media;
use App\Models\SiteSetting;
use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\DatabaseMigrations;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

class WebsiteIntegrationTest extends TestCase
{
    use DatabaseMigrations;

    protected function setUp(): void
    {
        parent::setUp();
        config(['queue.default' => 'database']);
        Storage::fake('local');
        Storage::fake('public', ['url' => config('filesystems.disks.public.url')]);
    }

    public function test_missing_singleton_is_diagnosed_and_safe_seeding_restores_both_endpoints_without_overwriting_edits(): void
    {
        $this->getJson('/api/v1/site-settings')->assertNotFound();
        $user = User::factory()->create();
        $this->withToken($user->createToken('test')->plainTextToken);
        $this->getJson('/api/v1/admin/site-settings')->assertNotFound();
        $this->artisan('app:check-website-integration')->expectsOutput('FAIL: Site Settings singleton exists')->assertFailed();
        $this->assertDatabaseCount('site_settings', 0);

        $this->seed(DatabaseSeeder::class);
        $this->getJson('/api/v1/site-settings')->assertOk();
        $this->getJson('/api/v1/admin/site-settings')->assertOk();
        $this->artisan('app:check-website-integration')->expectsOutput('FAIL: Site Settings contact email has replaced the seeded placeholder')->assertFailed();
        SiteSetting::findOrFail(1)->update(['site_title' => 'Fictional studio', 'contact_email' => 'hello@studio.invalid', 'navigation' => [['label' => 'Work', 'url' => '/projects']]]);
        $saved = SiteSetting::findOrFail(1)->getAttributes();
        $this->seed(DatabaseSeeder::class);
        $this->assertDatabaseCount('site_settings', 1);
        $this->assertDatabaseCount('users', 1);
        $this->assertSame($saved, SiteSetting::findOrFail(1)->getAttributes());
        $this->artisan('app:check-website-integration')->assertSuccessful();
    }

    public function test_diagnostics_detect_stalled_work_without_consuming_jobs_or_disclosing_content(): void
    {
        User::factory()->create();
        $media = Media::factory()->create(['status' => 'processing', 'created_at' => now()->subMinutes(6)]);
        ProcessMedia::dispatch($media->id);
        DB::table('jobs')->update(['created_at' => now()->subMinutes(6)->timestamp]);
        $job = DB::table('jobs')->first();
        $this->artisan('app:check-website-integration')
            ->expectsOutput('FAIL: No media processing for over five minutes')
            ->expectsOutput('FAIL: No queued work waiting for over five minutes')
            ->assertFailed();
        $this->assertSame('processing', $media->fresh()->status);
        $this->assertEquals($job, DB::table('jobs')->first());
        $this->assertDatabaseCount('failed_jobs', 0);
        $this->assertDatabaseCount('site_settings', 0);
    }

    public function test_diagnostics_reject_unsafe_queue_configuration_and_hide_database_errors(): void
    {
        config(['queue.default' => 'sync', 'queue.connections.database.retry_after' => 90, 'queue.connections.database.table' => 'missing_private_table']);
        $this->artisan('app:check-website-integration')
            ->expectsOutput('FAIL: Database queue with after-commit dispatch')
            ->expectsOutput('FAIL: Queue reservation exceeds wrapper deadline (110 seconds)')
            ->expectsOutput('FAIL: No queued work waiting for over five minutes')
            ->doesntExpectOutputToContain('missing_private_table')
            ->doesntExpectOutputToContain('SQLSTATE')
            ->assertFailed();
    }

    public function test_diagnostics_detect_pending_migrations_without_running_them(): void
    {
        $migration = DB::table('migrations')->where('migration', '2026_11_23_135452_extend_website_content')->first();
        try {
            DB::table('migrations')->where('id', $migration->id)->delete();
            $migrations = DB::table('migrations')->orderBy('id')->get();
            $this->artisan('app:check-website-integration')
                ->expectsOutput('FAIL: All application migrations are applied')
                ->assertFailed();
            $this->assertEquals($migrations, DB::table('migrations')->orderBy('id')->get());
            $this->assertDatabaseCount('site_settings', 0);
        } finally {
            DB::table('migrations')->insert((array) $migration);
        }
    }

    public function test_diagnostics_reject_relative_or_credential_bearing_media_urls_without_printing_them(): void
    {
        foreach (['/storage', 'https://private-user:private-password@media.example.test'] as $url) {
            Storage::fake('public', ['url' => $url]);
            $this->artisan('app:check-website-integration')
                ->expectsOutput('FAIL: Absolute HTTP(S) media URLs without credentials')
                ->doesntExpectOutputToContain($url)
                ->assertFailed();
        }
        Storage::fake('public', ['url' => 'https://media.example.test/storage']);
        $this->artisan('app:check-website-integration')
            ->expectsOutput('PASS: Absolute HTTP(S) media URLs without credentials')
            ->assertFailed();
        $this->assertDatabaseCount('site_settings', 0);
    }

    #[DataProvider('supportedImages')]
    public function test_database_worker_processes_uploads_and_exhausted_retries_mark_media_failed(string $extension): void
    {
        $user = User::factory()->create();
        $this->withToken($user->createToken('test')->plainTextToken);
        $response = $this->postJson('/api/v1/admin/media', ['file' => UploadedFile::fake()->image('controlled.'.$extension, 30, 20)])
            ->assertCreated()->assertJsonPath('data.status', 'processing');
        $media = Media::findOrFail($response->json('data.id'));
        $this->assertDatabaseCount('jobs', 1);
        $this->workOnce();
        $ready = $this->getJson('/api/v1/admin/media/'.$media->id)->assertOk()->assertJsonPath('data.status', 'ready');
        foreach (['url', 'thumbnail_url'] as $field) {
            $this->assertNotFalse(filter_var($ready->json('data.'.$field), FILTER_VALIDATE_URL));
        }
        $this->assertSame('ready', $media->fresh()->status);
        Storage::disk('public')->assertExists([$media->variantKey(), $media->variantKey('thumbnail')]);
        foreach (['display', 'thumbnail'] as $variant) {
            $image = getimagesizefromstring(Storage::disk('public')->get($media->variantKey($variant)));
            $this->assertSame(IMAGETYPE_WEBP, $image[2]);
            $this->assertSame([30, 20], [$image[0], $image[1]]);
        }
        Storage::disk('local')->assertMissing('uploads/'.$media->storage_key);
        $this->assertDatabaseCount('jobs', 0);

        $response = $this->postJson('/api/v1/admin/media', ['file' => UploadedFile::fake()->image('missing.'.$extension, 30, 20)])->assertCreated();
        $failed = Media::findOrFail($response->json('data.id'));
        Storage::disk('local')->delete('uploads/'.$failed->storage_key);
        for ($attempt = 1; $attempt <= 3; $attempt++) {
            DB::table('jobs')->update(['available_at' => now()->timestamp]);
            $this->workOnce();
            $this->assertSame($attempt === 3 ? 'failed' : 'processing', $failed->fresh()->status);
        }
        $this->assertDatabaseCount('jobs', 0);
        $this->assertDatabaseCount('failed_jobs', 1);
        Storage::disk('public')->assertMissing([$failed->variantKey(), $failed->variantKey('thumbnail')]);
        $this->artisan('app:check-website-integration')->expectsOutput('FAIL: No failed media requiring review')->assertFailed();
    }

    public static function supportedImages(): array
    {
        return ['JPEG' => ['jpeg'], 'PNG' => ['png'], 'WebP' => ['webp']];
    }

    private function workOnce(): void
    {
        $this->artisan('queue:work', ['connection' => 'database', '--once' => true, '--tries' => 3, '--sleep' => 0, '--timeout' => 60])->assertSuccessful();
    }
}
