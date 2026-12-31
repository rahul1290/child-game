<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateQuestionWorkflowTables extends Migration
{
    public function up()
    {
        Schema::create('question_versions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('question_id')->constrained('questions')->onDelete('cascade');
            $table->unsignedInteger('version_number');
            $table->string('status', 30)->default('draft');
            $table->json('snapshot_payload');
            $table->foreignId('created_by')->constrained('users')->onDelete('restrict');
            $table->foreignId('approved_by')->nullable()->constrained('users')->onDelete('set null');
            $table->timestamp('published_at')->nullable();
            $table->boolean('is_locked')->default(false);
            $table->timestamps();

            $table->unique(['question_id', 'version_number']);
            $table->index(['question_id', 'status']);
        });

        Schema::create('question_reviews', function (Blueprint $table) {
            $table->id();
            $table->foreignId('question_id')->constrained('questions')->onDelete('cascade');
            $table->foreignId('question_version_id')->nullable()->constrained('question_versions')->onDelete('set null');
            $table->foreignId('submitted_by')->constrained('users')->onDelete('restrict');
            $table->foreignId('reviewed_by')->nullable()->constrained('users')->onDelete('set null');
            $table->string('action', 30); // submitted, approved, rejected, changes_requested, published
            $table->text('comments')->nullable();
            $table->timestamp('reviewed_at')->nullable();
            $table->timestamps();

            $table->index(['question_id', 'action']);
        });

        Schema::create('question_editor_drafts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('question_id')->nullable()->constrained('questions')->onDelete('cascade');
            $table->foreignId('user_id')->constrained('users')->onDelete('cascade');
            $table->string('title', 191)->nullable();
            $table->json('draft_payload');
            $table->json('interaction_config')->nullable();
            $table->timestamp('last_autosaved_at')->nullable();
            $table->timestamps();

            $table->index(['user_id', 'question_id']);
        });
    }

    public function down()
    {
        Schema::dropIfExists('question_editor_drafts');
        Schema::dropIfExists('question_reviews');
        Schema::dropIfExists('question_versions');
    }
}
