<?php

namespace Tests\Feature;

use Illuminate\Filesystem\Filesystem;
use PHPUnit\Framework\Attributes\DataProvider;
use Symfony\Component\Process\Process;
use Tests\TestCase;

class CronQueueTest extends TestCase
{
    #[DataProvider('lockResults')]
    public function test_only_lock_contention_is_a_successful_skip(int $lockStatus, int $expectedStatus, bool $workerStarted): void
    {
        $directory = sys_get_temp_dir().'/portfolio-cron-'.bin2hex(random_bytes(8));
        $files = new Filesystem;
        $files->makeDirectory($directory.'/scripts', 0700, true);
        $files->makeDirectory($directory.'/storage/framework', 0700, true);
        $files->makeDirectory($directory.'/bin', 0700);
        try {
            $files->copy(base_path('scripts/cron-queue.sh'), $directory.'/scripts/cron-queue.sh');
            $files->put($directory.'/bin/flock', "#!/bin/sh\nexit \"\$PORTFOLIO_TEST_LOCK_STATUS\"\n");
            $files->put($directory.'/bin/timeout', "#!/bin/sh\necho WORKER_STARTED\n");
            chmod($directory.'/bin/flock', 0700);
            chmod($directory.'/bin/timeout', 0700);
            $process = new Process(['/bin/sh', $directory.'/scripts/cron-queue.sh'], env: [
                'PATH' => $directory.'/bin:'.getenv('PATH'),
                'PORTFOLIO_TEST_LOCK_STATUS' => (string) $lockStatus,
            ]);
            $process->run();
            $this->assertSame($expectedStatus, $process->getExitCode(), $process->getErrorOutput());
            $this->assertSame($workerStarted, str_contains($process->getOutput(), 'WORKER_STARTED'));
        } finally {
            $files->deleteDirectory($directory);
        }
    }

    public static function lockResults(): array
    {
        return [
            'lock acquired' => [0, 0, true],
            'another worker holds the lock' => [75, 0, false],
            'locking failed' => [2, 2, false],
        ];
    }
}
