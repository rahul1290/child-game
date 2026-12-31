<?php

namespace Tests\Feature;

use App\Models\SchoolClass;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AuthAndPermissionsTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(\RoleSeeder::class);
        $this->seed(\AcademicSeeder::class);
        $this->seed(\UserSeeder::class);
    }

    public function test_admin_can_login_and_fetch_profile()
    {
        $response = $this->postJson('/api/v1/auth/login', [
            'email' => env('ADMIN_DEFAULT_EMAIL', 'admin@kidslearning.local'),
            'password' => env('ADMIN_DEFAULT_PASSWORD', 'ChangeMeAdmin123!'),
        ]);

        $response->assertStatus(200)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.user.primary_role', User::ROLE_ADMIN);

        $token = $response->json('data.token');

        $meResponse = $this->withHeader('Authorization', 'Bearer ' . $token)
            ->getJson('/api/v1/auth/me');

        $meResponse->assertStatus(200)
            ->assertJsonPath('data.primary_role', User::ROLE_ADMIN);
    }

    public function test_invalid_login_fails_validation()
    {
        $response = $this->postJson('/api/v1/auth/login', [
            'email' => env('ADMIN_DEFAULT_EMAIL', 'admin@kidslearning.local'),
            'password' => 'wrong-password',
        ]);

        $response->assertStatus(422);
    }

    public function test_teacher_cannot_access_admin_endpoints()
    {
        $teacherLogin = $this->postJson('/api/v1/auth/login', [
            'email' => env('TEACHER_DEFAULT_EMAIL', 'teacher@kidslearning.local'),
            'password' => env('TEACHER_DEFAULT_PASSWORD', 'ChangeMeTeacher123!'),
        ]);
        $teacherLogin->assertStatus(200);
        $token = $teacherLogin->json('data.token');

        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->getJson('/api/v1/admin/teachers')
            ->assertStatus(403);

        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/admin/classes', [
                'grade_number' => 9,
                'code' => 'class_9',
                'name_en' => 'Class 9',
                'name_hi' => 'कक्षा 9',
            ])
            ->assertStatus(403);
    }

    public function test_parent_can_register_create_child_profile_without_pii_and_issue_student_token()
    {
        $registerResponse = $this->postJson('/api/v1/auth/register-parent', [
            'name' => 'Priya Sharma',
            'email' => 'priya@example.com',
            'password' => 'SecurePass123!',
            'password_confirmation' => 'SecurePass123!',
            'preferred_language' => 'hi',
            'consent_accepted' => true,
        ]);

        $registerResponse->assertStatus(201)
            ->assertJsonPath('data.user.primary_role', User::ROLE_PARENT);

        $parentToken = $registerResponse->json('data.token');
        $class1 = SchoolClass::where('grade_number', 1)->firstOrFail();

        $profileResponse = $this->withHeader('Authorization', 'Bearer ' . $parentToken)
            ->postJson('/api/v1/auth/student-profiles', [
                'display_name' => 'Ananya',
                'class_id' => $class1->id,
                'preferred_language' => 'hi',
                'avatar_key' => 'milo_explorer',
            ]);

        $profileResponse->assertStatus(201)
            ->assertJsonPath('data.display_name', 'Ananya')
            ->assertJsonPath('data.preferred_language', 'hi');

        $studentProfileId = $profileResponse->json('data.id');

        $tokenResponse = $this->withHeader('Authorization', 'Bearer ' . $parentToken)
            ->postJson('/api/v1/auth/student-profiles/' . $studentProfileId . '/token');

        $tokenResponse->assertStatus(200)
            ->assertJsonStructure(['data' => ['token', 'student_profile']]);

        $studentToken = $tokenResponse->json('data.token');
        $this->app->forgetInstance('auth');
        $this->withHeader('Authorization', 'Bearer ' . $studentToken)
            ->getJson('/api/v1/auth/me')
            ->assertStatus(200)
            ->assertJsonPath('data.primary_role', User::ROLE_STUDENT)
            ->assertJsonPath('data.email', null);
    }

    public function test_logout_revokes_token()
    {
        $login = $this->postJson('/api/v1/auth/login', [
            'email' => env('ADMIN_DEFAULT_EMAIL', 'admin@kidslearning.local'),
            'password' => env('ADMIN_DEFAULT_PASSWORD', 'ChangeMeAdmin123!'),
        ]);
        $token = $login->json('data.token');

        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/auth/logout')
            ->assertStatus(200);

        $this->assertDatabaseCount('personal_access_tokens', 0);
        $this->app->forgetInstance('auth');

        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->getJson('/api/v1/auth/me')
            ->assertStatus(401);
    }
}
