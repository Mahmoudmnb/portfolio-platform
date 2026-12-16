<?php

namespace App\Console\Commands;

use App\Models\Media;
use App\Models\SiteSetting;
use App\Rules\ContentUrl;
use Illuminate\Console\Command;
use Illuminate\Database\Migrations\Migrator;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;
use Throwable;

class CheckWebsiteIntegration extends Command
{
    protected $signature = 'app:check-website-integration';

    protected $description = 'Read-only checks for website settings and shared-hosting media queue prerequisites.';

    public function handle(Migrator $migrator): int
    {
        $this->line('CLI PHP: '.PHP_VERSION);
        $disk = (string) config('portfolio.media_disk');
        $checks = [
            'GD JPEG/PNG/WebP support' => fn (): bool => extension_loaded('gd') && (gd_info()['JPEG Support'] ?? false) && (gd_info()['PNG Support'] ?? false) && (gd_info()['WebP Support'] ?? false),
            'pcntl job timeouts' => fn (): bool => extension_loaded('pcntl') && function_exists('pcntl_alarm'),
            'Database queue with after-commit dispatch' => fn (): bool => config('queue.default') === 'database' && config('queue.connections.database.driver') === 'database' && config('queue.connections.database.after_commit') === true,
            'Queue reservation exceeds wrapper deadline (110 seconds)' => fn (): bool => (int) config('queue.connections.database.retry_after') > 110,
            'Writable framework storage' => fn (): bool => is_writable(storage_path('framework')) && is_writable(storage_path('logs')) && is_writable(base_path('bootstrap/cache')),
            'Writable private upload disk' => fn (): bool => $this->localDiskWritable('local'),
            'All application migrations are applied' => fn (): bool => $this->migrationsApplied($migrator),
            'Absolute HTTP(S) media URLs without credentials' => fn (): bool => Validator::make(
                ['url' => Storage::disk($disk)->url('integration-check/display.webp')],
                ['url' => ['required', new ContentUrl]]
            )->passes(),
            'Site Settings singleton exists' => fn (): bool => SiteSetting::whereKey(1)->exists(),
            'Site Settings contact email has replaced the seeded placeholder' => fn (): bool => SiteSetting::whereKey(1)->where('contact_email', 'not like', '%@example.test')->exists(),
            'No media processing for over five minutes' => fn (): bool => ! Media::where('status', 'processing')->where('created_at', '<', now()->subMinutes(5))->exists(),
            'No failed media requiring review' => fn (): bool => ! Media::where('status', 'failed')->exists(),
            'No queued work waiting for over five minutes' => function (): bool {
                $queue = config('queue.connections.database');

                return ! DB::connection($queue['connection'])->table($queue['table'])->where('queue', $queue['queue'])->where('created_at', '<', now()->subMinutes(5)->timestamp)->exists();
            },
        ];
        if (config('filesystems.disks.'.$disk.'.driver') === 's3') {
            $this->comment('SKIP: Remote media disk write/read check requires a controlled upload.');
        } else {
            $checks['Writable local media disk'] = fn (): bool => $this->localDiskWritable($disk);
        }
        $failed = false;
        foreach ($checks as $label => $check) {
            try {
                $passed = $check();
            } catch (Throwable) {
                $passed = false;
            }
            $this->line(($passed ? 'PASS: ' : 'FAIL: ').$label);
            $failed = $failed || ! $passed;
        }
        $this->comment('Read-only checks only. Verify the target database privately, cron PHP/path, timeout/flock, web-user permissions and an actual upload separately.');
        $this->comment('A passing result does not prove cron execution, content completeness or website acceptance. No records, files or jobs were changed.');

        return $failed ? self::FAILURE : self::SUCCESS;
    }

    private function migrationsApplied(Migrator $migrator): bool
    {
        $files = $migrator->getMigrationFiles(array_merge([database_path('migrations')], $migrator->paths()));

        return array_diff(array_keys($files), $migrator->getRepository()->getRan()) === [];
    }

    private function localDiskWritable(string $disk): bool
    {
        $configuration = config('filesystems.disks.'.$disk);

        return is_array($configuration)
            && ($configuration['driver'] ?? null) === 'local'
            && is_string($configuration['root'] ?? null)
            && is_dir($configuration['root'])
            && is_writable($configuration['root']);
    }
}
