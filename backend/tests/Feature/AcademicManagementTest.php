<?php

namespace Tests\Feature;

use App\Models\SchoolClass;
use App\Models\Subject;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AcademicManagementTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(\RoleSeeder::class);
        $this->seed(\AcademicSeeder::class);
        $this->seed(\UserSeeder::class);
    }

    public function test_seeded_classes_subjects_and_topics_are_accessible()
    {
        $this->getJson('/api/v1/classes')
            ->assertStatus(200)
            ->assertJsonCount(8, 'data');

        $this->getJson('/api/v1/subjects')
            ->assertStatus(200)
            ->assertJsonCount(5, 'data');

        $class1 = SchoolClass::where('grade_number', 1)->firstOrFail();
        $math = Subject::where('code', 'math')->firstOrFail();

        $this->getJson('/api/v1/topics?class_id=' . $class1->id . '&subject_id=' . $math->id)
            ->assertStatus(200)
            ->assertJsonCount(3, 'data');
    }

    public function test_admin_can_create_teacher_and_manage_academics()
    {
        $login = $this->postJson('/api/v1/auth/login', [
            'email' => env('ADMIN_DEFAULT_EMAIL', 'admin@kidslearning.local'),
            'password' => env('ADMIN_DEFAULT_PASSWORD', 'ChangeMeAdmin123!'),
        ]);
        $token = $login->json('data.token');

        $teacherRes = $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/admin/teachers', [
                'name' => 'Rohan Verma',
                'email' => 'rohan@school.local',
                'password' => 'TeacherPass123!',
            ]);
        $teacherRes->assertStatus(201)
            ->assertJsonPath('data.primary_role', 'teacher');

        $classRes = $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/admin/classes', [
                'grade_number' => 9,
                'code' => 'class_9',
                'name_en' => 'Class 9',
                'name_hi' => 'कक्षा 9',
                'sort_order' => 9,
            ]);
        $classRes->assertStatus(201);
        $classId = $classRes->json('data.id');

        $math = Subject::where('code', 'math')->firstOrFail();
        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/admin/topics', [
                'class_id' => $classId,
                'subject_id' => $math->id,
                'code' => 'linear_equations',
                'name_en' => 'Linear Equations',
                'name_hi' => 'रैखिक समीकरण',
            ])
            ->assertStatus(201);
    }
}
