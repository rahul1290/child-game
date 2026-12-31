<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateToddlerLearningWorldsAndActivitiesTables extends Migration
{
    public function up()
    {
        Schema::create('learning_worlds', function (Blueprint $table) {
            $table->id();
            $table->string('slug', 60)->unique();
            $table->string('name_en', 120);
            $table->string('name_hi', 120);
            $table->string('description_en', 255)->nullable();
            $table->string('description_hi', 255)->nullable();
            $table->string('icon_key', 60)->default('sparkles');
            $table->string('color_hex', 20)->default('#38BDF8');
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        Schema::create('activity_types', function (Blueprint $table) {
            $table->id();
            $table->string('slug', 60)->unique();
            $table->string('name_en', 120);
            $table->string('name_hi', 120);
            $table->string('description', 255)->nullable();
            $table->unsignedInteger('current_schema_version')->default(1);
            $table->unsignedInteger('min_renderer_version')->default(1);
            $table->json('json_schema');
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        Schema::create('activity_templates', function (Blueprint $table) {
            $table->id();
            $table->foreignId('activity_type_id')->constrained('activity_types')->onDelete('cascade');
            $table->string('slug', 80)->unique();
            $table->string('name_en', 120);
            $table->string('name_hi', 120);
            $table->string('age_group', 20)->default('2-3');
            $table->string('thumbnail_url', 191)->nullable();
            $table->unsignedInteger('schema_version')->default(1);
            $table->json('default_config');
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        Schema::create('activities', function (Blueprint $table) {
            $table->id();
            $table->uuid('uuid')->unique();
            $table->foreignId('learning_world_id')->constrained('learning_worlds')->onDelete('restrict');
            $table->foreignId('activity_type_id')->constrained('activity_types')->onDelete('restrict');
            $table->foreignId('class_id')->nullable()->constrained('classes')->onDelete('set null');
            $table->string('age_group', 20)->default('2-3'); // 2-3, 3-4, 4-5
            $table->string('difficulty', 20)->default('easy'); // easy, medium, hard
            $table->string('status', 30)->default('draft'); // draft, pending, approved, published, rejected, changes_requested, archived
            $table->foreignId('character_id')->nullable()->constrained('characters')->onDelete('set null');
            $table->unsignedSmallInteger('stars_reward')->default(1);
            $table->string('sticker_key', 60)->nullable();
            $table->unsignedInteger('current_version')->default(1);
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->foreignId('created_by')->nullable()->constrained('users')->onDelete('set null');
            $table->foreignId('updated_by')->nullable()->constrained('users')->onDelete('set null');
            $table->foreignId('approved_by')->nullable()->constrained('users')->onDelete('set null');
            $table->timestamp('published_at')->nullable();
            $table->softDeletes();
            $table->timestamps();

            $table->index(['learning_world_id', 'age_group', 'status'], 'act_world_age_status_idx');
            $table->index(['activity_type_id', 'status'], 'act_type_status_idx');
        });

        Schema::create('activity_translations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('activity_id')->constrained('activities')->onDelete('cascade');
            $table->string('language_code', 5); // en, hi
            $table->string('title', 180);
            $table->text('instruction_text');
            $table->string('hint_text', 255)->nullable();
            $table->string('positive_feedback', 255)->nullable();
            $table->string('audio_path', 191)->nullable();
            $table->timestamps();

            $table->unique(['activity_id', 'language_code'], 'act_trans_unique');
        });

        Schema::create('activity_configurations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('activity_id')->constrained('activities')->onDelete('cascade');
            $table->foreignId('activity_template_id')->nullable()->constrained('activity_templates')->onDelete('set null');
            $table->unsignedInteger('schema_version')->default(1);
            $table->unsignedInteger('renderer_version')->default(1);
            $table->json('config_json');
            $table->json('milo_settings_json')->nullable();
            $table->timestamps();

            $table->index('activity_id', 'act_cfg_act_id_idx');
        });

        Schema::create('activity_answers', function (Blueprint $table) {
            $table->id();
            $table->foreignId('activity_id')->constrained('activities')->onDelete('cascade');
            $table->string('answer_type', 40);
            $table->json('answer_json');
            $table->timestamps();

            $table->index('activity_id', 'act_ans_act_id_idx');
        });

        Schema::create('activity_assets', function (Blueprint $table) {
            $table->id();
            $table->foreignId('activity_id')->nullable()->constrained('activities')->onDelete('set null');
            $table->string('asset_key', 80)->unique();
            $table->string('asset_type', 30); // image, svg, audio, lottie, rive
            $table->string('name_en', 120);
            $table->string('name_hi', 120);
            $table->foreignId('media_id')->nullable()->constrained('question_media')->onDelete('set null');
            $table->string('file_path', 191)->nullable();
            $table->longText('svg_content')->nullable();
            $table->string('checksum_sha256', 64)->nullable();
            $table->unsignedInteger('asset_version')->default(1);
            $table->json('metadata')->nullable();
            $table->timestamps();

            $table->index('asset_type', 'act_asset_type_idx');
        });
    }

    public function down()
    {
        Schema::dropIfExists('activity_assets');
        Schema::dropIfExists('activity_answers');
        Schema::dropIfExists('activity_configurations');
        Schema::dropIfExists('activity_translations');
        Schema::dropIfExists('activities');
        Schema::dropIfExists('activity_templates');
        Schema::dropIfExists('activity_types');
        Schema::dropIfExists('learning_worlds');
    }
}
