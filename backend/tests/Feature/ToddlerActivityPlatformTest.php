<?php

namespace Tests\Feature;

use App\Models\Activity;
use App\Models\ActivityType;
use App\Models\LearningWorld;
use App\Models\StudentProfile;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ToddlerActivityPlatformTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(\RoleSeeder::class);
        $this->seed(\AcademicSeeder::class);
        $this->seed(\UserSeeder::class);
        $this->seed(\CharacterSeeder::class);
        $this->seed(\ToddlerEditionSeeder::class);
    }

    public function test_seeded_learning_worlds_and_30_plus_toddler_activities_available_on_mobile()
    {
        $worldsRes = $this->getJson('/api/v1/mobile/learning-worlds')->assertStatus(200);
        $this->assertCount(6, $worldsRes->json('data'));

        $activitiesRes = $this->getJson('/api/v1/mobile/activities')->assertStatus(200);
        $this->assertGreaterThanOrEqual(30, count($activitiesRes->json('data')));
    }

    public function test_teacher_submit_admin_approve_publish_and_toddler_completion_flow()
    {
        $teacherLogin = $this->postJson('/api/v1/auth/login', [
            'email' => env('TEACHER_DEFAULT_EMAIL', 'teacher@kidslearning.local'),
            'password' => env('TEACHER_DEFAULT_PASSWORD', 'ChangeMeTeacher123!'),
        ])->assertStatus(200);
        $teacherToken = $teacherLogin->json('data.token');

        $world = LearningWorld::where('slug', 'color-world')->firstOrFail();
        $type = ActivityType::where('slug', 'find_color')->firstOrFail();

        $createRes = $this->withHeader('Authorization', 'Bearer ' . $teacherToken)
            ->postJson('/api/v1/activities', [
                'learning_world_id' => $world->id,
                'activity_type_id' => $type->id,
                'age_group' => '2-3',
                'difficulty' => 'easy',
                'stars_reward' => 2,
                'sticker_key' => 'sticker_custom_blue',
                'translations' => [
                    'en' => [
                        'title' => 'Find Blue Sky',
                        'instruction_text' => 'Tap the blue sky!',
                        'positive_feedback' => 'Yay! Blue sky!',
                    ],
                    'hi' => [
                        'title' => 'नीला आसमान खोजें',
                        'instruction_text' => 'नीले आसमान पर टैप करें!',
                        'positive_feedback' => 'वाह! नीला आसमान!',
                    ],
                ],
                'config_json' => [
                    'schema_version' => 1,
                    'activity_type' => 'find_color',
                    'choices' => [
                        ['id' => 'sky', 'emoji' => '🌤️', 'label_en' => 'Sky', 'label_hi' => 'आसमान', 'color_hex' => '#38BDF8'],
                    ],
                ],
                'answer_json' => ['type' => 'choice', 'correct_id' => 'sky'],
            ])
            ->assertStatus(201);

        $actId = $createRes->json('data.id');

        // Teacher cannot approve or publish directly
        $this->withHeader('Authorization', 'Bearer ' . $teacherToken)
            ->postJson("/api/v1/activities/{$actId}/publish")
            ->assertStatus(403);

        // Teacher submits for approval
        $this->withHeader('Authorization', 'Bearer ' . $teacherToken)
            ->postJson("/api/v1/activities/{$actId}/submit")
            ->assertStatus(200);

        // Admin approves & publishes
        $adminLogin = $this->postJson('/api/v1/auth/login', [
            'email' => env('ADMIN_DEFAULT_EMAIL', 'admin@kidslearning.local'),
            'password' => env('ADMIN_DEFAULT_PASSWORD', 'ChangeMeAdmin123!'),
        ])->assertStatus(200);
        $adminToken = $adminLogin->json('data.token');
        $this->app->forgetInstance('auth');

        $this->withHeader('Authorization', 'Bearer ' . $adminToken)
            ->postJson("/api/v1/activities/{$actId}/approve", ['comments' => 'Great!'])
            ->assertStatus(200);

        $pubRes = $this->withHeader('Authorization', 'Bearer ' . $adminToken)
            ->postJson("/api/v1/activities/{$actId}/publish")
            ->assertStatus(200);
        $this->assertSame(Activity::STATUS_PUBLISHED, $pubRes->json('data.status'));

        // Record completion & verify gentle star reward
        $student = StudentProfile::first();
        $sessionRes = $this->postJson('/api/v1/mobile/activities/sessions', [
            'student_profile_id' => $student ? $student->id : 1,
            'activity_id' => $actId,
            'age_group' => '2-3',
            'language_code' => 'hi',
            'stars_earned' => 2,
        ])->assertStatus(200);

        $this->assertEquals(2, $sessionRes->json('data.session.stars_earned'));
    }
}
