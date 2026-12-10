<?php

namespace App\Console\Commands;

use App\Models\UserVideo;
use App\Services\CreditService;
use Illuminate\Console\Command;

/**
 * One-off cleanup for uploads stuck from before uploads started processing
 * synchronously (see UserStudioController::uploadVideo): without a queue
 * worker these never reached a terminal state, so they sit in the studio
 * forever as "processing". Marks them failed and refunds the credit so the
 * account can simply re-upload.
 */
class RescueStuckVideos extends Command
{
    protected $signature = 'chefni:rescue-stuck-videos {--minutes=10 : Age before a non-terminal upload counts as stuck}';

    protected $description = 'Fail and refund uploads stuck processing from before synchronous processing';

    public function handle(CreditService $credits): int
    {
        $cutoff = now()->subMinutes((int) $this->option('minutes'));

        $stuck = UserVideo::query()
            ->whereIn('status', [
                UserVideo::STATUS_QUEUED,
                UserVideo::STATUS_COMPRESSING,
                UserVideo::STATUS_TRANSCRIBING,
                UserVideo::STATUS_EXTRACTING,
            ])
            ->where('created_at', '<', $cutoff)
            ->get();

        foreach ($stuck as $video) {
            $video->update([
                'status' => UserVideo::STATUS_FAILED,
                'failure_reason' => 'Processing stalled and was reset. Please try uploading again.',
                'processing_finished_at' => now(),
            ]);

            if ($video->user) {
                $credits->refund($video->user, $video->id);
            }
        }

        $this->info("Rescued {$stuck->count()} stuck upload(s).");

        return self::SUCCESS;
    }
}
