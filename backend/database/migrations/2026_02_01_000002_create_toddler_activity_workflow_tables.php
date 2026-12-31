<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateToddlerActivityWorkflowTables extends Migration
{
    public function up()
    {
        Schema::create('activity_versions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('activity_id')->constrained('activities')->onDelete('cascade');
            $table->unsignedInteger('version_number');
            $table->json('snapshot_json');
            $table->string('checksum_sha256', 64);
            $table->boolean('is_published')->default(false);
            $table->foreignId('created_by')->nullable()->constrained('users')->onDelete('set null');
            $table->timestamp('published_at')->nullable();
            $table->timestamps();

            $table->unique(['activity_id', 'version_number'], 'act_ver_unique');
        });

        Schema::create('activity_reviews', function (Blueprint $table) {
            $table->id();
            $table->foreignId('activity_id')->constrained('activities')->onDelete('cascade');
            $table->foreignId('reviewer_id')->constrained('users')->onDelete('cascade');
            $table->string('decision', 30); // approved, rejected, changes_requested
            $table->text('comments')->nullable();
            $table->unsignedInteger('reviewed_version')->default(1);
            $table->timestamps();

            $table->index(['activity_id', 'decision'], 'act_rev_act_dec_idx');
        });

        Schema::create('activity_editor_drafts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('activity_id')->nullable()->constrained('activities')->onDelete('cascade');
            $table->foreignId('user_id')->constrained('users')->onDelete('cascade');
            $table->foreignId('learning_world_id')->nullable()->constrained('learning_worlds')->onDelete('set null');
            $table->foreignId('activity_type_id')->nullable()->constrained('activity_types')->onDelete('set null');
            $table->string('age_group', 20)->nullable();
            $table->json('draft_payload');
            $table->timestamps();

            $table->index(['user_id', 'activity_id'], 'act_draft_user_act_idx');
        });
    }

    public function down()
    {
        Schema::dropIfExists('activity_editor_drafts');
        Schema::dropIfExists('activity_reviews');
        Schema::dropIfExists('activity_versions');
    }
}
