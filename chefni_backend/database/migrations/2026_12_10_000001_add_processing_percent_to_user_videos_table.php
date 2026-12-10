<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('user_videos', function (Blueprint $table) {
            // FFmpeg's own progress within the compressing stage, so the
            // client can show real movement instead of sitting on a single
            // fixed percentage for however long the encode takes.
            $table->unsignedTinyInteger('processing_percent')->nullable()->after('status');
        });
    }

    public function down(): void
    {
        Schema::table('user_videos', function (Blueprint $table) {
            $table->dropColumn('processing_percent');
        });
    }
};
