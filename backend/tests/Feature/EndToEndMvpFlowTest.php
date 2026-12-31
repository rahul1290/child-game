<?php

namespace Tests\Feature;

use App\Models\Character;
use App\Models\Game;
use App\Models\SchoolClass;
use App\Models\Subject;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class EndToEndMvpFlowTest extends TestCase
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
        $this->seed(\GameSeeder::class);
    }

    public function test_complete_end_to_end_mvp_flow()
    {
        // 1. Teacher logs in and creates an interactive math_blocks question via Visual Editor payload
        $teacherLogin = $this->postJson('/api/v1/auth/login', [
            'email' => env('TEACHER_DEFAULT_EMAIL', 'teacher@kidslearning.local'),
            'password' => env('TEACHER_DEFAULT_PASSWORD', 'ChangeMeTeacher123!'),
        ])->assertStatus(200);
        $teacherToken = $teacherLogin->json('data.token');

        $class1 = SchoolClass::where('grade_number', 1)->firstOrFail();
        $math = Subject::where('code', 'math')->firstOrFail();
        $milo = Character::where('slug', 'milo')->firstOrFail();

        $createRes = $this->withHeader('Authorization', 'Bearer ' . $teacherToken)
            ->postJson('/api/v1/questions', [
                'class_id' => $class1->id,
                'subject_id' => $math->id,
                'question_type' => 'interactive',
                'difficulty' => 'easy',
                'points' => 20,
                'translations' => [
                    'en' => ['question_text' => 'Add 3 + 2 using blocks'],
                    'hi' => ['question_text' => 'ब्लॉक से 3 + 2 जोड़ें'],
                ],
                'interaction' => [
                    'interaction_type' => 'math_blocks',
                    'config_json' => [
                        'schema_version' => 1,
                        'interaction_type' => 'math_blocks',
                        'renderer_version' => 1,
                        'expression' => ['left' => 3, 'operator' => '+', 'right' => 2],
                        'answer' => ['type' => 'number', 'correct_value' => 5],
                    ],
                ],
                'character_setting' => [
                    'character_id' => $milo->id,
                    'intro_state' => 'talking',
                    'success_state' => 'celebrating',
                    'failure_state' => 'encouraging',
                ],
            ])->assertStatus(201);

        $questionId = $createRes->json('data.id');

        // 2. Teacher submits question for approval
        $this->withHeader('Authorization', 'Bearer ' . $teacherToken)
            ->postJson('/api/v1/questions/' . $questionId . '/submit')
            ->assertStatus(200)
            ->assertJsonPath('data.status', 'pending');

        // 3. Admin approves and publishes release
        $adminLogin = $this->postJson('/api/v1/auth/login', [
            'email' => env('ADMIN_DEFAULT_EMAIL', 'admin@kidslearning.local'),
            'password' => env('ADMIN_DEFAULT_PASSWORD', 'ChangeMeAdmin123!'),
        ])->assertStatus(200);
        $adminToken = $adminLogin->json('data.token');

        $this->app->forgetInstance('auth');
        $this->postJson(
            '/api/v1/questions/' . $questionId . '/approve',
            ['comments' => 'Great interactive task'],
            ['Authorization' => 'Bearer ' . $adminToken]
        )
            ->assertStatus(200)
            ->assertJsonPath('data.status', 'approved');

        $this->postJson(
            '/api/v1/admin/releases/publish',
            ['release_notes' => 'MVP release'],
            ['Authorization' => 'Bearer ' . $adminToken]
        )
            ->assertStatus(201)
            ->assertJsonPath('data.version_number', 1);

        // 4. Student downloads offline pack, acknowledges, plays offline, and syncs progress
        $parentLogin = $this->postJson('/api/v1/auth/login', [
            'email' => env('PARENT_DEFAULT_EMAIL', 'parent@kidslearning.local'),
            'password' => env('PARENT_DEFAULT_PASSWORD', 'ChangeMeParent123!'),
        ])->assertStatus(200);
        $parentToken = $parentLogin->json('data.token');
        $studentProfileId = $parentLogin->json('data.user.parent_profile.students.0.id');

        $this->app->forgetInstance('auth');
        $studentToken = $this->postJson(
            '/api/v1/auth/student-profiles/' . $studentProfileId . '/token',
            [],
            ['Authorization' => 'Bearer ' . $parentToken]
        )
            ->assertStatus(200)
            ->json('data.token');

        $this->app->forgetInstance('auth');
        $syncRes = $this->getJson(
            '/api/v1/mobile/sync?since_version=0&class_id=' . $class1->id . '&language=hi',
            ['Authorization' => 'Bearer ' . $studentToken]
        )
            ->assertStatus(200)
            ->assertJsonPath('data.latest_version', 1);

        $downloadedQuestion = collect($syncRes->json('data.questions'))->firstWhere('id', $questionId);
        $this->assertNotNull($downloadedQuestion);
        $this->assertEquals(5, $downloadedQuestion['interaction']['config_json']['answer']['correct_value']);

        $this->postJson(
            '/api/v1/mobile/sync/acknowledge',
            [
                'version_number' => 1,
                'class_id' => $class1->id,
                'language_code' => 'hi',
            ],
            ['Authorization' => 'Bearer ' . $studentToken]
        )->assertStatus(200);

        $game = Game::where('slug', 'math_challenge')->firstOrFail();
        $sessionId = $this->postJson(
            '/api/v1/mobile/sessions',
            [
                'game_id' => $game->id,
                'class_id' => $class1->id,
                'subject_id' => $math->id,
                'language_code' => 'hi',
                'mode' => 'offline',
                'total_questions' => 1,
            ],
            ['Authorization' => 'Bearer ' . $studentToken]
        )->assertStatus(201)->json('data.id');

        $this->postJson(
            '/api/v1/mobile/sessions/' . $sessionId . '/answers',
            [
                'answers' => [
                    [
                        'question_id' => $questionId,
                        'submitted_answer' => ['value' => 5],
                        'time_spent_ms' => 3100,
                    ],
                ],
            ],
            ['Authorization' => 'Bearer ' . $studentToken]
        )
            ->assertStatus(200)
            ->assertJsonPath('data.session.correct_count', 1)
            ->assertJsonPath('data.session.score', 20)
            ->assertJsonPath('data.student_profile.stars_total', 1);
    }
}
