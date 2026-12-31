<?php

namespace Tests\Feature;

use App\Models\AppRelease;
use App\Models\Question;
use App\Models\QuestionVersion;
use App\Models\SchoolClass;
use App\Models\Subject;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ApprovalAndPublishingTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(\RoleSeeder::class);
        $this->seed(\AcademicSeeder::class);
        $this->seed(\UserSeeder::class);
        $this->seed(\InteractionTypeSeeder::class);
        $this->seed(\CharacterSeeder::class);
    }

    protected function loginToken($email, $password)
    {
        $res = $this->postJson('/api/v1/auth/login', [
            'email' => $email,
            'password' => $password,
        ]);
        return $res->json('data.token');
    }

    public function test_full_approval_publishing_versioning_and_tombstone_workflow()
    {
        $teacherToken = $this->loginToken(
            env('TEACHER_DEFAULT_EMAIL', 'teacher@kidslearning.local'),
            env('TEACHER_DEFAULT_PASSWORD', 'ChangeMeTeacher123!')
        );
        $adminToken = $this->loginToken(
            env('ADMIN_DEFAULT_EMAIL', 'admin@kidslearning.local'),
            env('ADMIN_DEFAULT_PASSWORD', 'ChangeMeAdmin123!')
        );

        $class1 = SchoolClass::where('grade_number', 1)->firstOrFail();
        $math = Subject::where('code', 'math')->firstOrFail();

        // 1. Teacher creates an interactive counting question
        $createRes = $this->withHeader('Authorization', 'Bearer ' . $teacherToken)
            ->postJson('/api/v1/questions', [
                'class_id' => $class1->id,
                'subject_id' => $math->id,
                'question_type' => 'interactive',
                'difficulty' => 'easy',
                'translations' => [
                    'en' => ['question_text' => 'Count 3 apples'],
                    'hi' => ['question_text' => '3 सेब गिनें'],
                ],
                'interaction' => [
                    'interaction_type' => 'object_counting',
                    'config_json' => [
                        'schema_version' => 1,
                        'interaction_type' => 'object_counting',
                        'renderer_version' => 1,
                        'objects' => [
                            ['id' => 'a1', 'asset_key' => 'red_apple', 'position' => ['x' => 40, 'y' => 100]],
                            ['id' => 'a2', 'asset_key' => 'red_apple', 'position' => ['x' => 120, 'y' => 100]],
                            ['id' => 'a3', 'asset_key' => 'red_apple', 'position' => ['x' => 200, 'y' => 100]],
                        ],
                        'answer' => ['type' => 'number', 'correct_value' => 3],
                    ],
                ],
            ]);
        $createRes->assertStatus(201);
        $questionId = $createRes->json('data.id');

        // 2. Teacher submits for approval
        $this->withHeader('Authorization', 'Bearer ' . $teacherToken)
            ->postJson('/api/v1/questions/' . $questionId . '/submit')
            ->assertStatus(200)
            ->assertJsonPath('data.status', 'pending');

        // Teacher cannot approve or publish
        $this->withHeader('Authorization', 'Bearer ' . $teacherToken)
            ->postJson('/api/v1/questions/' . $questionId . '/approve')
            ->assertStatus(403);

        $this->withHeader('Authorization', 'Bearer ' . $teacherToken)
            ->postJson('/api/v1/admin/releases/publish')
            ->assertStatus(403);

        // 3. Admin requests changes
        $this->app->forgetInstance('auth');
        $this->withHeader('Authorization', 'Bearer ' . $adminToken)
            ->postJson('/api/v1/questions/' . $questionId . '/request-changes', [
                'comments' => 'Please add a Hindi hint for Class 1 kids.',
            ])
            ->assertStatus(200)
            ->assertJsonPath('data.status', 'changes_requested');

        // 4. Teacher updates & resubmits
        $this->app->forgetInstance('auth');
        $this->withHeader('Authorization', 'Bearer ' . $teacherToken)
            ->putJson('/api/v1/questions/' . $questionId, [
                'translations' => [
                    'en' => ['question_text' => 'Count 3 apples', 'hint_text' => 'Tap each apple!'],
                    'hi' => ['question_text' => '3 सेब गिनें', 'hint_text' => 'हर सेब पर टैप करें!'],
                ],
            ])
            ->assertStatus(200)
            ->assertJsonPath('data.status', 'draft');

        $this->withHeader('Authorization', 'Bearer ' . $teacherToken)
            ->postJson('/api/v1/questions/' . $questionId . '/submit')
            ->assertStatus(200)
            ->assertJsonPath('data.status', 'pending');

        // 5. Admin approves and publishes Release v1
        $this->app->forgetInstance('auth');
        $this->withHeader('Authorization', 'Bearer ' . $adminToken)
            ->postJson('/api/v1/questions/' . $questionId . '/approve', [
                'comments' => 'Looks great!',
            ])
            ->assertStatus(200)
            ->assertJsonPath('data.status', 'approved');

        $publishRes = $this->withHeader('Authorization', 'Bearer ' . $adminToken)
            ->postJson('/api/v1/admin/releases/publish', [
                'release_notes' => 'First release',
            ]);
        $publishRes->assertStatus(201)
            ->assertJsonPath('data.version_number', 1);

        $question = Question::findOrFail($questionId);
        $this->assertEquals('published', $question->status);
        $v1Id = $question->published_version_id;
        $this->assertTrue(QuestionVersion::findOrFail($v1Id)->is_locked);

        // 6. Editing a published question creates v2 draft while keeping v1 live & locked
        $this->app->forgetInstance('auth');
        $this->withHeader('Authorization', 'Bearer ' . $teacherToken)
            ->putJson('/api/v1/questions/' . $questionId, [
                'difficulty' => 'medium',
            ])
            ->assertStatus(200)
            ->assertJsonPath('data.status', 'draft')
            ->assertJsonPath('data.current_version', 2);

        $question->refresh();
        $this->assertEquals($v1Id, $question->published_version_id);

        // 7. Admin deletes question & publishes Release v2 -> creates tombstone
        $this->app->forgetInstance('auth');
        $this->withHeader('Authorization', 'Bearer ' . $adminToken)
            ->deleteJson('/api/v1/questions/' . $questionId)
            ->assertStatus(200);

        $publishV2 = $this->withHeader('Authorization', 'Bearer ' . $adminToken)
            ->postJson('/api/v1/admin/releases/publish', [
                'release_notes' => 'Tombstone release',
            ]);
        $publishV2->assertStatus(201)
            ->assertJsonPath('data.version_number', 2);

        $releaseV2 = AppRelease::where('version_number', 2)->firstOrFail();
        $this->assertDatabaseHas('release_questions', [
            'app_release_id' => $releaseV2->id,
            'question_id' => $questionId,
            'is_deleted_tombstone' => 1,
            'change_type' => 'deleted',
        ]);
    }
}
