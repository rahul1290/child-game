<?php

use App\Models\ParentProfile;
use App\Models\Role;
use App\Models\SchoolClass;
use App\Models\StudentProfile;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    public function run()
    {
        $adminEmail = env('ADMIN_DEFAULT_EMAIL');
        $adminPassword = env('ADMIN_DEFAULT_PASSWORD');

        if (empty($adminEmail) || empty($adminPassword)) {
            throw new RuntimeException('ADMIN_DEFAULT_EMAIL and ADMIN_DEFAULT_PASSWORD must be configured in environment before seeding.');
        }

        $adminRole = Role::where('slug', User::ROLE_ADMIN)->first();
        $teacherRole = Role::where('slug', User::ROLE_TEACHER)->first();
        $parentRole = Role::where('slug', User::ROLE_PARENT)->first();
        $studentRole = Role::where('slug', User::ROLE_STUDENT)->first();

        $admin = User::updateOrCreate(
            ['email' => $adminEmail],
            [
                'name' => env('ADMIN_DEFAULT_NAME', 'Platform Admin'),
                'primary_role' => User::ROLE_ADMIN,
                'is_active' => true,
                'email_verified_at' => now(),
                'password' => Hash::make($adminPassword),
            ]
        );
        if ($adminRole) {
            $admin->roles()->syncWithoutDetaching([$adminRole->id]);
        }

        if (filter_var(env('SEED_DEMO_ACCOUNTS', false), FILTER_VALIDATE_BOOLEAN)) {
            $teacherEmail = env('TEACHER_DEFAULT_EMAIL', 'teacher@kidslearning.local');
            $teacherPassword = env('TEACHER_DEFAULT_PASSWORD');
            if ($teacherPassword) {
                $teacher = User::updateOrCreate(
                    ['email' => $teacherEmail],
                    [
                        'name' => 'Demo Teacher',
                        'primary_role' => User::ROLE_TEACHER,
                        'is_active' => true,
                        'email_verified_at' => now(),
                        'password' => Hash::make($teacherPassword),
                    ]
                );
                if ($teacherRole) {
                    $teacher->roles()->syncWithoutDetaching([$teacherRole->id => ['assigned_by' => $admin->id]]);
                }
            }

            $parentEmail = env('PARENT_DEFAULT_EMAIL', 'parent@kidslearning.local');
            $parentPassword = env('PARENT_DEFAULT_PASSWORD');
            if ($parentPassword) {
                $parent = User::updateOrCreate(
                    ['email' => $parentEmail],
                    [
                        'name' => 'Demo Parent',
                        'primary_role' => User::ROLE_PARENT,
                        'is_active' => true,
                        'email_verified_at' => now(),
                        'password' => Hash::make($parentPassword),
                    ]
                );
                if ($parentRole) {
                    $parent->roles()->syncWithoutDetaching([$parentRole->id]);
                }

                $parentProfile = ParentProfile::updateOrCreate(
                    ['user_id' => $parent->id],
                    [
                        'display_name' => 'Demo Parent',
                        'preferred_language' => 'en',
                        'consent_accepted_at' => now(),
                    ]
                );

                $class1 = SchoolClass::where('grade_number', 1)->first();
                if ($class1) {
                    $studentUser = User::updateOrCreate(
                        ['username' => 'aarav_demo'],
                        [
                            'name' => 'Aarav',
                            'primary_role' => User::ROLE_STUDENT,
                            'is_active' => true,
                        ]
                    );
                    if ($studentRole) {
                        $studentUser->roles()->syncWithoutDetaching([$studentRole->id => ['assigned_by' => $parent->id]]);
                    }

                    StudentProfile::updateOrCreate(
                        ['user_id' => $studentUser->id],
                        [
                            'parent_profile_id' => $parentProfile->id,
                            'class_id' => $class1->id,
                            'display_name' => 'Aarav',
                            'avatar_key' => 'milo_explorer',
                            'preferred_language' => 'en',
                        ]
                    );
                }
            }
        }
    }
}
