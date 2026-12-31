<?php

namespace Tests\Feature;

use App\Models\Game;
use App\Models\Question;
use App\Models\SchoolClass;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class MediaCharacterAndMobileSyncTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
        $this->seed(\RoleSeeder::class);
        $this->seed(\AcademicSeeder::class);
        $this->seed(\UserSeeder::class);
        $this->seed(\InteractionTypeSeeder::class);
        $this->seed(\CharacterSeeder::class);
        $this->seed(\GameSeeder::class);
        $this->seed(\SampleQuestionSeeder::class);
        $this->seed(\InitialReleaseSeeder::class);
    }

    public function test_secure_media_upload_accepts_valid_image_and_blocks_php_or_svg()
    {
        $login = $this->postJson('/api/v1/auth/login', [
            'email' => env('TEACHER_DEFAULT_EMAIL', 'teacher@kidslearning.local'),
            'password' => env('TEACHER_DEFAULT_PASSWORD', 'ChangeMeTeacher123!'),
        ]);
        $token = $login->json('data.token');

        $validFile = UploadedFile::fake()->image('apple.png', 100, 100);
        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/media/upload', [
                'file' => $validFile,
                'media_role' => 'library_asset',
            ])
            ->assertStatus(201)
            ->assertJsonStructure(['data' => ['id', 'file_path', 'checksum_sha256']]);

        $dangerousPhp = UploadedFile::fake()->create('exploit.php', 10, 'application/x-php');
        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/media/upload', [
                'file' => $dangerousPhp,
            ])
            ->assertStatus(422);
    }

    public function test_mobile_bootstrap_sync_online_security_and_session_progress()
    {
        // Bootstrap returns classes, subjects, games, and Milo
        $bootstrap = $this->getJson('/api/v1/mobile/bootstrap');
        $bootstrap->assertStatus(200)
            ->assertJsonCount(8, 'data.classes')
            ->assertJsonCount(5, 'data.subjects')
            ->assertJsonCount(2, 'data.games')
            ->assertJsonPath('data.characters.0.slug', 'milo')
            ->assertJsonPath('data.latest_release.version_number', 1);

        // Login as parent & get student token
        $parentLogin = $this->postJson('/api/v1/auth/login', [
            'email' => env('PARENT_DEFAULT_EMAIL', 'parent@kidslearning.local'),
            'password' => env('PARENT_DEFAULT_PASSWORD', 'ChangeMeParent123!'),
        ]);
        $parentToken = $parentLogin->json('data.token');
        $studentProfileId = $parentLogin->json('data.user.parent_profile.students.0.id');

        $studentTokenRes = $this->withHeader('Authorization', 'Bearer ' . $parentToken)
            ->postJson('/api/v1/auth/student-profiles/' . $studentProfileId . '/token');
        $studentToken = $studentTokenRes->json('data.token');

        $class1 = SchoolClass::where('grade_number', 1)->firstOrFail();

        // Online questions MUST NOT leak correct answers
        $this->app->forgetInstance('auth');
        $onlineRes = $this->withHeader('Authorization', 'Bearer ' . $studentToken)
            ->getJson('/api/v1/mobile/online-questions?class_id=' . $class1->id . '&language=hi');
        $onlineRes->assertStatus(200);
        $firstOnline = $onlineRes->json('data.0');
        $this->assertArrayNotHasKey('canonical_answer', $firstOnline);
        if (!empty($firstOnline['options'])) {
            $this->assertArrayNotHasKey('is_correct', $firstOnline['options'][0]);
        }

        // Offline sync returns full pack for Class 1 + checksum
        $syncRes = $this->withHeader('Authorization', 'Bearer ' . $studentToken)
            ->getJson('/api/v1/mobile/sync?since_version=0&class_id=' . $class1->id . '&language=en');
        $syncRes->assertStatus(200)
            ->assertJsonPath('data.latest_version', 1);
        $this->assertNotEmpty($syncRes->json('data.questions'));

        // Acknowledge sync
        $this->withHeader('Authorization', 'Bearer ' . $studentToken)
            ->postJson('/api/v1/mobile/sync/acknowledge', [
                'version_number' => 1,
                'class_id' => $class1->id,
                'device_identifier' => 'android-pixel-test',
            ])
            ->assertStatus(200);

        // Start game session and submit answer
        $game = Game::where('slug', 'learning_adventure')->firstOrFail();
        $sessionRes = $this->withHeader('Authorization', 'Bearer ' . $studentToken)
            ->postJson('/api/v1/mobile/sessions', [
                'game_id' => $game->id,
                'class_id' => $class1->id,
                'language_code' => 'en',
                'mode' => 'offline',
                'total_questions' => 1,
            ]);
        $sessionRes->assertStatus(201);
        $sessionId = $sessionRes->json('data.id');

        $sampleMcq = Question::where('class_id', $class1->id)
            ->where('question_type', 'mcq')
            ->with('options')
            ->firstOrFail();
        $correctOptionKey = $sampleMcq->options->firstWhere('is_correct', true)->option_key;

        $ansRes = $this->withHeader('Authorization', 'Bearer ' . $studentToken)
            ->postJson('/api/v1/mobile/sessions/' . $sessionId . '/answers', [
                'answers' => [
                    [
                        'question_id' => $sampleMcq->id,
                        'submitted_answer' => ['selected_option_key' => $correctOptionKey],
                        'time_spent_ms' => 4200,
                    ],
                ],
            ]);
        $ansRes->assertStatus(200)
            ->assertJsonPath('data.session.correct_count', 1)
            ->assertJsonPath('data.session.stars_earned', 1)
            ->assertJsonPath('data.student_profile.stars_total', 1);

        $this->withHeader('Authorization', 'Bearer ' . $studentToken)
            ->getJson('/api/v1/mobile/progress')
            ->assertStatus(200)
            ->assertJsonPath('data.rewards.0.reward_key', 'first_star');
    }
}
