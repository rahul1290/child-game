<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateCharacterTables extends Migration
{
    public function up()
    {
        Schema::create('characters', function (Blueprint $table) {
            $table->id();
            $table->string('slug', 60)->unique();
            $table->string('name_en', 100);
            $table->string('name_hi', 100);
            $table->string('description_en', 255)->nullable();
            $table->string('description_hi', 255)->nullable();
            $table->string('default_avatar_path', 191)->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        Schema::create('character_animations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('character_id')->constrained('characters')->onDelete('cascade');
            $table->string('state_key', 40); // idle, talking, thinking, happy, encouraging, celebrating, wave
            $table->string('format', 20)->default('lottie'); // rive, lottie
            $table->string('file_path', 191);
            $table->string('state_machine_name', 100)->nullable();
            $table->string('artboard_name', 100)->nullable();
            $table->unsignedInteger('duration_ms')->nullable();
            $table->string('checksum_sha256', 64)->nullable();
            $table->unsignedInteger('asset_version')->default(1);
            $table->boolean('is_published')->default(false);
            $table->timestamps();

            $table->unique(['character_id', 'state_key', 'format'], 'char_anim_unique');
        });

        Schema::create('character_message_translations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('character_id')->constrained('characters')->onDelete('cascade');
            $table->string('event_key', 40); // greeting, question_start, thinking, correct, incorrect, level_complete
            $table->string('language_code', 5);
            $table->text('message_text');
            $table->string('audio_path', 191)->nullable();
            $table->string('audio_checksum', 64)->nullable();
            $table->timestamps();

            $table->index(['character_id', 'event_key', 'language_code'], 'char_msg_lookup_idx');
        });

        Schema::create('question_character_settings', function (Blueprint $table) {
            $table->id();
            $table->foreignId('question_id')->unique()->constrained('questions')->onDelete('cascade');
            $table->foreignId('character_id')->constrained('characters')->onDelete('restrict');
            $table->string('intro_state', 40)->default('talking');
            $table->string('success_state', 40)->default('celebrating');
            $table->string('failure_state', 40)->default('encouraging');
            $table->text('custom_intro_en')->nullable();
            $table->text('custom_intro_hi')->nullable();
            $table->boolean('show_character')->default(true);
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('question_character_settings');
        Schema::dropIfExists('character_message_translations');
        Schema::dropIfExists('character_animations');
        Schema::dropIfExists('characters');
    }
}
