<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateStudentProfilesTable extends Migration
{
    public function up()
    {
        Schema::create('student_profiles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->nullable()->unique()->constrained('users')->onDelete('set null');
            $table->foreignId('parent_profile_id')->constrained('parent_profiles')->onDelete('cascade');
            $table->foreignId('class_id')->constrained('classes')->onDelete('restrict');
            $table->string('display_name', 80);
            $table->string('avatar_key', 60)->default('milo_explorer');
            $table->string('preferred_language', 5)->default('en');
            $table->unsignedInteger('stars_total')->default(0);
            $table->unsignedInteger('xp_total')->default(0);
            $table->unsignedInteger('streak_days')->default(0);
            $table->timestamp('last_active_at')->nullable();
            $table->timestamps();

            $table->index(['parent_profile_id', 'class_id']);
        });
    }

    public function down()
    {
        Schema::dropIfExists('student_profiles');
    }
}
