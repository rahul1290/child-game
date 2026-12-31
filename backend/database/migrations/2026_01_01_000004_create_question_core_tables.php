<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateQuestionCoreTables extends Migration
{
    public function up()
    {
        Schema::create('questions', function (Blueprint $table) {
            $table->id();
            $table->uuid('uuid')->unique();
            $table->foreignId('class_id')->constrained('classes')->onDelete('restrict');
            $table->foreignId('subject_id')->constrained('subjects')->onDelete('restrict');
            $table->foreignId('topic_id')->nullable()->constrained('topics')->onDelete('set null');
            $table->foreignId('created_by')->constrained('users')->onDelete('restrict');
            $table->string('question_type', 30); // mcq, true_false, fill_blank, matching, interactive
            $table->string('difficulty', 20)->default('easy'); // easy, medium, hard
            $table->string('status', 30)->default('draft'); // draft, pending, approved, published, rejected, changes_requested, archived
            $table->unsignedInteger('current_version')->default(1);
            $table->unsignedBigInteger('published_version_id')->nullable();
            $table->json('canonical_answer')->nullable();
            $table->unsignedInteger('points')->default(10);
            $table->unsignedInteger('estimated_seconds')->default(30);
            $table->boolean('is_interactive')->default(false);
            $table->softDeletes();
            $table->timestamps();

            $table->index(['class_id', 'subject_id', 'status']);
            $table->index(['created_by', 'status']);
            $table->index(['question_type', 'difficulty', 'status']);
        });

        Schema::create('question_media', function (Blueprint $table) {
            $table->id();
            $table->foreignId('question_id')->nullable()->constrained('questions')->onDelete('cascade');
            $table->foreignId('uploaded_by')->constrained('users')->onDelete('restrict');
            $table->string('media_role', 40)->default('library_asset');
            $table->string('disk', 40)->default('public');
            $table->string('file_path', 191);
            $table->string('original_filename', 191);
            $table->string('mime_type', 100);
            $table->unsignedBigInteger('file_size_bytes');
            $table->string('checksum_sha256', 64)->index();
            $table->unsignedInteger('width')->nullable();
            $table->unsignedInteger('height')->nullable();
            $table->unsignedInteger('duration_ms')->nullable();
            $table->string('alt_text_en', 191)->nullable();
            $table->string('alt_text_hi', 191)->nullable();
            $table->unsignedInteger('asset_version')->default(1);
            $table->timestamps();

            $table->index(['question_id', 'media_role']);
        });

        Schema::create('question_translations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('question_id')->constrained('questions')->onDelete('cascade');
            $table->string('language_code', 5); // en, hi
            $table->text('question_text');
            $table->text('explanation_text')->nullable();
            $table->text('hint_text')->nullable();
            $table->foreignId('audio_media_id')->nullable()->constrained('question_media')->onDelete('set null');
            $table->timestamps();

            $table->unique(['question_id', 'language_code']);
        });

        Schema::create('question_options', function (Blueprint $table) {
            $table->id();
            $table->foreignId('question_id')->constrained('questions')->onDelete('cascade');
            $table->string('option_key', 30);
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->boolean('is_correct')->default(false);
            $table->foreignId('media_id')->nullable()->constrained('question_media')->onDelete('set null');
            $table->timestamps();

            $table->unique(['question_id', 'option_key']);
            $table->index(['question_id', 'sort_order']);
        });

        Schema::create('question_option_translations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('question_option_id')->constrained('question_options')->onDelete('cascade');
            $table->string('language_code', 5);
            $table->text('option_text');
            $table->timestamps();

            $table->unique(['question_option_id', 'language_code'], 'q_opt_trans_unique');
        });

        Schema::create('question_matches', function (Blueprint $table) {
            $table->id();
            $table->foreignId('question_id')->constrained('questions')->onDelete('cascade');
            $table->string('pair_key', 30);
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->foreignId('left_media_id')->nullable()->constrained('question_media')->onDelete('set null');
            $table->foreignId('right_media_id')->nullable()->constrained('question_media')->onDelete('set null');
            $table->timestamps();

            $table->unique(['question_id', 'pair_key']);
        });

        Schema::create('question_match_translations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('question_match_id')->constrained('question_matches')->onDelete('cascade');
            $table->string('language_code', 5);
            $table->string('left_text', 255);
            $table->string('right_text', 255);
            $table->timestamps();

            $table->unique(['question_match_id', 'language_code'], 'q_match_trans_unique');
        });

        Schema::create('question_blanks', function (Blueprint $table) {
            $table->id();
            $table->foreignId('question_id')->constrained('questions')->onDelete('cascade');
            $table->string('blank_key', 30);
            $table->unsignedSmallInteger('blank_index')->default(0);
            $table->boolean('case_sensitive')->default(false);
            $table->timestamps();

            $table->unique(['question_id', 'blank_key']);
        });

        Schema::create('question_blank_answers', function (Blueprint $table) {
            $table->id();
            $table->foreignId('question_blank_id')->constrained('question_blanks')->onDelete('cascade');
            $table->string('accepted_answer', 191);
            $table->boolean('is_primary')->default(true);
            $table->string('language_code', 5)->nullable();
            $table->timestamps();

            $table->index(['question_blank_id', 'is_primary']);
        });
    }

    public function down()
    {
        Schema::dropIfExists('question_blank_answers');
        Schema::dropIfExists('question_blanks');
        Schema::dropIfExists('question_match_translations');
        Schema::dropIfExists('question_matches');
        Schema::dropIfExists('question_option_translations');
        Schema::dropIfExists('question_options');
        Schema::dropIfExists('question_translations');
        Schema::dropIfExists('question_media');
        Schema::dropIfExists('questions');
    }
}
