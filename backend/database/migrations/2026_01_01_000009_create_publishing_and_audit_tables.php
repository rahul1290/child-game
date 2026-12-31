<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreatePublishingAndAuditTables extends Migration
{
    public function up()
    {
        Schema::create('app_releases', function (Blueprint $table) {
            $table->id();
            $table->unsignedInteger('version_number')->unique();
            $table->text('release_notes')->nullable();
            $table->unsignedInteger('min_renderer_version')->default(1);
            $table->string('manifest_checksum', 64)->nullable();
            $table->string('status', 30)->default('draft'); // draft, published, archived
            $table->foreignId('published_by')->nullable()->constrained('users')->onDelete('set null');
            $table->timestamp('published_at')->nullable();
            $table->timestamps();

            $table->index(['status', 'version_number']);
        });

        Schema::create('release_questions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('app_release_id')->constrained('app_releases')->onDelete('cascade');
            $table->unsignedBigInteger('question_id')->index();
            $table->foreignId('question_version_id')->nullable()->constrained('question_versions')->onDelete('set null');
            $table->unsignedBigInteger('class_id')->index();
            $table->string('change_type', 20); // added, updated, deleted
            $table->boolean('is_deleted_tombstone')->default(false);
            $table->string('payload_checksum', 64)->nullable();
            $table->timestamps();

            $table->unique(['app_release_id', 'question_id']);
            $table->index(['app_release_id', 'class_id']);
        });

        Schema::create('release_assets', function (Blueprint $table) {
            $table->id();
            $table->foreignId('app_release_id')->constrained('app_releases')->onDelete('cascade');
            $table->string('asset_type', 40);
            $table->string('asset_key', 100);
            $table->string('file_path', 191);
            $table->string('checksum_sha256', 64);
            $table->unsignedBigInteger('file_size_bytes')->default(0);
            $table->unsignedInteger('asset_version')->default(1);
            $table->timestamps();

            $table->unique(['app_release_id', 'asset_key']);
        });

        Schema::create('student_sync_logs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('student_profile_id')->constrained('student_profiles')->onDelete('cascade');
            $table->foreignId('app_release_id')->nullable()->constrained('app_releases')->onDelete('set null');
            $table->unsignedInteger('last_acknowledged_version')->default(0);
            $table->unsignedBigInteger('class_id')->nullable();
            $table->string('language_code', 5)->nullable();
            $table->string('sync_status', 30); // started, downloaded, acknowledged, failed
            $table->string('device_identifier', 100)->nullable();
            $table->text('error_message')->nullable();
            $table->timestamp('synced_at')->nullable();
            $table->timestamps();

            $table->index(['student_profile_id', 'sync_status']);
        });

        Schema::create('audit_logs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->nullable()->constrained('users')->onDelete('set null');
            $table->string('action', 80)->index();
            $table->string('entity_type', 80)->nullable();
            $table->unsignedBigInteger('entity_id')->nullable();
            $table->json('old_values')->nullable();
            $table->json('new_values')->nullable();
            $table->string('ip_address', 45)->nullable();
            $table->string('user_agent', 191)->nullable();
            $table->timestamp('created_at')->useCurrent();

            $table->index(['entity_type', 'entity_id']);
            $table->index('created_at');
        });
    }

    public function down()
    {
        Schema::dropIfExists('audit_logs');
        Schema::dropIfExists('student_sync_logs');
        Schema::dropIfExists('release_assets');
        Schema::dropIfExists('release_questions');
        Schema::dropIfExists('app_releases');
    }
}
