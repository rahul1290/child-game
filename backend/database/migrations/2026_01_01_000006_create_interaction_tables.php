<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateInteractionTables extends Migration
{
    public function up()
    {
        Schema::create('interaction_types', function (Blueprint $table) {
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

        Schema::create('interaction_templates', function (Blueprint $table) {
            $table->id();
            $table->foreignId('interaction_type_id')->constrained('interaction_types')->onDelete('cascade');
            $table->string('slug', 80)->unique();
            $table->string('name_en', 120);
            $table->string('name_hi', 120);
            $table->string('thumbnail_url', 191)->nullable();
            $table->unsignedInteger('schema_version')->default(1);
            $table->json('default_config');
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        Schema::create('question_interactions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('question_id')->constrained('questions')->onDelete('cascade');
            $table->foreignId('interaction_type_id')->constrained('interaction_types')->onDelete('restrict');
            $table->foreignId('interaction_template_id')->nullable()->constrained('interaction_templates')->onDelete('set null');
            $table->unsignedInteger('schema_version')->default(1);
            $table->unsignedInteger('renderer_version')->default(1);
            $table->json('config_json');
            $table->boolean('is_primary')->default(true);
            $table->timestamps();

            $table->index(['question_id', 'is_primary']);
        });

        Schema::create('interaction_steps', function (Blueprint $table) {
            $table->id();
            $table->foreignId('question_interaction_id')->constrained('question_interactions')->onDelete('cascade');
            $table->unsignedSmallInteger('step_order')->default(1);
            $table->string('step_key', 60);
            $table->string('instruction_en', 255)->nullable();
            $table->string('instruction_hi', 255)->nullable();
            $table->json('step_config');
            $table->timestamps();

            $table->unique(['question_interaction_id', 'step_key']);
        });

        Schema::create('interaction_assets', function (Blueprint $table) {
            $table->id();
            $table->foreignId('question_interaction_id')->nullable()->constrained('question_interactions')->onDelete('set null');
            $table->string('asset_key', 80)->unique();
            $table->string('category', 40);
            $table->string('name_en', 120);
            $table->string('name_hi', 120);
            $table->foreignId('media_id')->nullable()->constrained('question_media')->onDelete('set null');
            $table->string('file_path', 191)->nullable();
            $table->string('mime_type', 100)->nullable();
            $table->string('checksum_sha256', 64)->nullable();
            $table->unsignedInteger('asset_version')->default(1);
            $table->json('metadata')->nullable();
            $table->timestamps();

            $table->index('category');
        });

        Schema::create('editor_components', function (Blueprint $table) {
            $table->id();
            $table->string('component_key', 80)->unique();
            $table->string('category', 40);
            $table->string('label_en', 120);
            $table->string('label_hi', 120);
            $table->string('icon_name', 60)->default('box');
            $table->json('default_props');
            $table->json('prop_schema');
            $table->boolean('is_active')->default(true);
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->timestamps();

            $table->index(['category', 'is_active']);
        });

        Schema::create('interaction_type_components', function (Blueprint $table) {
            $table->id();
            $table->foreignId('interaction_type_id')->constrained('interaction_types')->onDelete('cascade');
            $table->foreignId('editor_component_id')->constrained('editor_components')->onDelete('cascade');
            $table->boolean('is_required')->default(false);
            $table->unsignedInteger('max_instances')->nullable();
            $table->timestamps();

            $table->unique(['interaction_type_id', 'editor_component_id'], 'it_comp_unique');
        });

        Schema::create('interaction_events', function (Blueprint $table) {
            $table->id();
            $table->foreignId('question_interaction_id')->constrained('question_interactions')->onDelete('cascade');
            $table->string('event_name', 60);
            $table->string('trigger_type', 40);
            $table->string('action_type', 40);
            $table->json('event_config');
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('interaction_events');
        Schema::dropIfExists('interaction_type_components');
        Schema::dropIfExists('editor_components');
        Schema::dropIfExists('interaction_assets');
        Schema::dropIfExists('interaction_steps');
        Schema::dropIfExists('question_interactions');
        Schema::dropIfExists('interaction_templates');
        Schema::dropIfExists('interaction_types');
    }
}
