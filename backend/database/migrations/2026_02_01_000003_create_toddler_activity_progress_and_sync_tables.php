<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateToddlerActivityProgressAndSyncTables extends Migration
{
    public function up()
    {
        Schema::create('activity_sessions', function (Blueprint $table) {
            $table->id();
            $table->uuid('session_uuid')->unique();
            $table->foreignId('student_profile_id')->constrained('student_profiles')->onDelete('cascade');
            $table->foreignId('learning_world_id')->nullable()->constrained('learning_worlds')->onDelete('set null');
            $table->foreignId('activity_id')->nullable()->constrained('activities')->onDelete('set null');
            $table->string('age_group', 20)->default('2-3');
            $table->string('language_code', 5)->default('en');
            $table->boolean('completed')->default(false);
            $table->unsignedInteger('attempts_count')->default(1);
            $table->unsignedSmallInteger('stars_earned')->default(1);
            $table->unsignedInteger('duration_ms')->default(0);
            $table->timestamp('completed_at')->nullable();
            $table->timestamps();

            $table->index(['student_profile_id', 'learning_world_id'], 'act_sess_stu_world_idx');
        });

        Schema::create('activity_progress', function (Blueprint $table) {
            $table->id();
            $table->foreignId('student_profile_id')->constrained('student_profiles')->onDelete('cascade');
            $table->foreignId('learning_world_id')->constrained('learning_worlds')->onDelete('cascade');
            $table->foreignId('activity_id')->constrained('activities')->onDelete('cascade');
            $table->string('age_group', 20)->default('2-3');
            $table->unsignedInteger('completions_count')->default(0);
            $table->unsignedInteger('stars_earned')->default(0);
            $table->timestamp('last_played_at')->nullable();
            $table->json('completed_payload_json')->nullable();
            $table->timestamps();

            $table->unique(['student_profile_id', 'activity_id'], 'act_prog_stu_act_unique');
        });

        Schema::create('activity_rewards', function (Blueprint $table) {
            $table->id();
            $table->foreignId('student_profile_id')->constrained('student_profiles')->onDelete('cascade');
            $table->foreignId('activity_id')->nullable()->constrained('activities')->onDelete('set null');
            $table->string('reward_type', 30)->default('sticker'); // star, sticker, badge
            $table->string('reward_key', 80);
            $table->string('title_en', 120);
            $table->string('title_hi', 120);
            $table->string('icon_emoji', 20)->default('⭐');
            $table->timestamp('earned_at')->useCurrent();
            $table->timestamps();

            $table->index(['student_profile_id', 'reward_key'], 'act_rew_stu_key_idx');
        });

        Schema::create('release_activities', function (Blueprint $table) {
            $table->id();
            $table->foreignId('app_release_id')->constrained('app_releases')->onDelete('cascade');
            $table->unsignedBigInteger('activity_id')->index();
            $table->foreignId('activity_version_id')->nullable()->constrained('activity_versions')->onDelete('set null');
            $table->string('age_group', 20)->index();
            $table->string('change_type', 20); // added, updated, deleted
            $table->boolean('is_deleted_tombstone')->default(false);
            $table->string('payload_checksum', 64)->nullable();
            $table->timestamps();

            $table->unique(['app_release_id', 'activity_id'], 'rel_act_unique');
            $table->index(['app_release_id', 'age_group'], 'rel_act_ver_age_idx');
        });
    }

    public function down()
    {
        Schema::dropIfExists('release_activities');
        Schema::dropIfExists('activity_rewards');
        Schema::dropIfExists('activity_progress');
        Schema::dropIfExists('activity_sessions');
    }
}
