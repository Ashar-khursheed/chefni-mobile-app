<?php

namespace App\Http\Controllers;

use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\BinaryFileResponse;

/**
 * Serves files from the `public` disk through Laravel instead of relying on
 * the web server to follow `public/storage` itself.
 *
 * That symlink is correctly created and points at the right place, but this
 * host's web server still 404s requests for files that genuinely exist
 * behind it - a known shared-hosting quirk where the static-file path never
 * follows the symlink. Laravel can read the same files directly without
 * going through that layer at all.
 */
class MediaController extends Controller
{
    /** Top-level folders this is allowed to serve from the public disk. */
    private const ALLOWED_PREFIXES = ['reels', 'thumbnails', 'assets'];

    public function show(string $path): BinaryFileResponse
    {
        $prefix = strtok($path, '/');

        if (
            ! in_array($prefix, self::ALLOWED_PREFIXES, true)
            || str_contains($path, '..')
            || ! Storage::disk('public')->exists($path)
        ) {
            abort(404);
        }

        $absolute = Storage::disk('public')->path($path);

        // BinaryFileResponse handles Range requests itself, which video
        // playback and seeking depend on.
        return response()->file($absolute);
    }
}
