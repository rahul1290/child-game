<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateGameTables extends Migration
{
    public function up()
    {
        Schema::create('games', function (Blueprint $table) {
            $table->id();
            $table->string('slug', 60)->unique();
            $table->string('name_en', 120);
            $table->string('name_hi', 120);
            $table->string('description_en', 255)->nullable();
            $table->string('description_hi', 255)->nullable();
            $table->string('game_engine_type', 40);
            $table->json('config_json');
            $table->string('icon_key', 60)->default('gamepad');
            $table->boolean('is_active')->default(true);
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->timestamps();
        });

        Schema::create('game_sessions', function (Blueprint $table) {
            $table->id();
            $table->uuid('session_uuid')->unique();
            $table->foreignId('student_profile_id')->constrained('student_profiles')->onDelete('cascade');
            $table->foreignId('game_id')->constrained('games')->onDelete('restrict');
            $table->foreignId('class_id')->constrained('classes')->onDelete('restrict');
            $table->foreignId('subject_id')->nullable()->constrained('subjects')->onDelete('set null');
            $table->string('language_code', 5)->default('en');
            $table->string('mode', 20)->default('online'); // online, offline
            $table->unsignedInteger('total_questions')->default(0);
            $table->unsignedInteger('correct_count')->default(0);
            $table->unsignedInteger('score')->default(0);
            $table->unsignedInteger('stars_earned')->default(0);
            $table->timestamp('started_at');
            $table->timestamp('completed_at')->nullable();
            $table->timestamp('synced_at')->nullable();
            $table->timestamps();

            $table->index(['student_profile_id', 'game_id']);
        });

        Schema::create('game_session_answers', function (Blueprint $table) {
            $table->id();
            $table->foreignId('game_session_id')->constrained('game_sessions')->onDelete('cascade');
            $table->foreignId('question_id')->constrained('questions')->onDelete('cascade');
            $table->foreignId('question_version_id')->nullable()->constrained('question_versions')->onDelete('set null');
            $table->json('submitted_answer');
            $table->boolean('is_correct')->default(false);
            $table->unsignedInteger('points_awarded')->default(0);
            $table->unsignedInteger('time_spent_ms')->default(0);
            $table->unsignedSmallInteger('hints_used')->default(0);
            $table->timestamp('answered_at');
            $table->timestamps();

            $table->unique(['game_session_id', 'question_id'], 'session_question_unique');
        });

        Schema::create('student_progress', function (Blueprint $table) {
            $table->id();
            $table->foreignId('student_profile_id')->constrained('student_profiles')->onDelete('cascade');
            $table->foreignId('class_id')->constrained('classes')->onDelete('restrict');
            $table->foreignId('subject_id')->constrained('subjects')->onDelete('restrict');
            $table->foreignId('topic_id')->nullable()->constrained('topics')->onDelete('set null');
            $table->unsignedInteger('questions_attempted')->default(0);
            $table->unsignedInteger('questions_correct')->default(0);
            $table->unsignedInteger('total_stars')->default(0);
            $table->decimal('mastery_percent', 5, 2)->default(0);
            $table->timestamp('last_played_at')->nullable();
            $table->timestamps();

            $table->unique(['student_profile_id', 'class_id', 'subject_id', 'topic_id'], 'student_progress_unique');
        });

        Schema::create('student_rewards', function (Blueprint $table) {
            $table->id();
            $table->foreignId('student_profile_id')->constrained('student_profiles')->onDelete('cascade');
            $table->string('reward_key', 60);
            $table->string('title_en', 120);
            $table->string('title_hi', 120);
            $table->unsignedInteger('stars_cost')->default(0);
            $table->string('badge_icon', 60)->default('star');
            $table->timestamp('earned_at');
            $table->json('metadata')->nullable();
            $table->timestamps();

            $table->index(['student_profile_id', 'reward_key']);
        });
    }

    public function down()
    {
        Schema::dropIfExists('student_rewards');
        Schema::dropIfExists('student_progress');
        Schema::dropIfExists('game_session_answers');
        Schema::dropIfExists('game_sessions');
        Schema::dropIfExists('games');
    }
}
