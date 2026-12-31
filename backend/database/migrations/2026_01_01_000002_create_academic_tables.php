<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateAcademicTables extends Migration
{
    public function up()
    {
        Schema::create('classes', function (Blueprint $table) {
            $table->id();
            $table->unsignedTinyInteger('grade_number')->unique();
            $table->string('code', 30)->unique();
            $table->string('name_en', 100);
            $table->string('name_hi', 100);
            $table->string('description_en', 255)->nullable();
            $table->string('description_hi', 255)->nullable();
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->boolean('is_active')->default(true);
            $table->timestamps();

            $table->index(['is_active', 'sort_order']);
        });

        Schema::create('subjects', function (Blueprint $table) {
            $table->id();
            $table->string('code', 50)->unique();
            $table->string('name_en', 120);
            $table->string('name_hi', 120);
            $table->string('description_en', 255)->nullable();
            $table->string('description_hi', 255)->nullable();
            $table->string('icon_key', 60)->nullable();
            $table->string('color_hex', 20)->default('#4F46E5');
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->boolean('is_active')->default(true);
            $table->timestamps();

            $table->index(['is_active', 'sort_order']);
        });

        Schema::create('topics', function (Blueprint $table) {
            $table->id();
            $table->foreignId('class_id')->constrained('classes')->onDelete('cascade');
            $table->foreignId('subject_id')->constrained('subjects')->onDelete('cascade');
            $table->string('code', 80);
            $table->string('name_en', 150);
            $table->string('name_hi', 150);
            $table->string('description_en', 255)->nullable();
            $table->string('description_hi', 255)->nullable();
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->boolean('is_active')->default(true);
            $table->timestamps();

            $table->unique(['class_id', 'subject_id', 'code']);
            $table->index(['class_id', 'subject_id', 'is_active']);
        });
    }

    public function down()
    {
        Schema::dropIfExists('topics');
        Schema::dropIfExists('subjects');
        Schema::dropIfExists('classes');
    }
}
