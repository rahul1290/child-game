<?php

namespace Tests\Feature;

use App\Models\Question;
use App\Models\Role;
use App\Models\SchoolClass;
use App\Models\Subject;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class QuestionManagementTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(\RoleSeeder::class);
        $this->seed(\AcademicSeeder::class);
        $this->seed(\UserSeeder::class);
        $this->seed(\InteractionTypeSeeder::class);
    }

    protected function loginAsTeacher()
    {
        $res = $this->postJson('/api/v1/auth/login', [
            'email' => env('TEACHER_DEFAULT_EMAIL', 'teacher@kidslearning.local'),
            'password' => env('TEACHER_DEFAULT_PASSWORD', 'ChangeMeTeacher123!'),
        ]);
        return $res->json('data.token');
    }

    public function test_teacher_can_create_all_standard_question_types_with_bilingual_translations()
    {
        $token = $this->loginAsTeacher();
        $class1 = SchoolClass::where('grade_number', 1)->firstOrFail();
        $math = Subject::where('code', 'math')->firstOrFail();

        // 1. MCQ
        $mcqRes = $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/questions', [
                'class_id' => $class1->id,
                'subject_id' => $math->id,
                'question_type' => 'mcq',
                'difficulty' => 'easy',
                'translations' => [
                    'en' => ['question_text' => 'What is 1 + 1?', 'explanation_text' => '1 + 1 = 2'],
                    'hi' => ['question_text' => '1 + 1 कितना होता है?', 'explanation_text' => '1 + 1 = 2'],
                ],
                'options' => [
                    ['option_key' => 'A', 'is_correct' => false, 'translations' => ['en' => '1', 'hi' => '1']],
                    ['option_key' => 'B', 'is_correct' => true, 'translations' => ['en' => '2', 'hi' => '2']],
                ],
            ]);
        $mcqRes->assertStatus(201)->assertJsonPath('data.status', 'draft');
        $mcqId = $mcqRes->json('data.id');

        // 2. True/False
        $tfRes = $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/questions', [
                'class_id' => $class1->id,
                'subject_id' => $math->id,
                'question_type' => 'true_false',
                'correct_boolean' => true,
                'translations' => [
                    'en' => ['question_text' => '4 is an even number.'],
                    'hi' => ['question_text' => '4 एक सम संख्या है।'],
                ],
            ]);
        $tfRes->assertStatus(201);

        // 3. Fill Blank
        $fbRes = $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/questions', [
                'class_id' => $class1->id,
                'subject_id' => $math->id,
                'question_type' => 'fill_blank',
                'translations' => [
                    'en' => ['question_text' => '3 + ___ = 5'],
                    'hi' => ['question_text' => '3 + ___ = 5'],
                ],
                'blanks' => [
                    ['blank_key' => 'blank_1', 'accepted_answers' => ['2', 'two']],
                ],
            ]);
        $fbRes->assertStatus(201);

        // 4. Matching
        $matchRes = $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/questions', [
                'class_id' => $class1->id,
                'subject_id' => $math->id,
                'question_type' => 'matching',
                'translations' => [
                    'en' => ['question_text' => 'Match numbers'],
                    'hi' => ['question_text' => 'संख्याओं का मिलान करें'],
                ],
                'matches' => [
                    ['pair_key' => 'p1', 'translations' => ['en' => ['left_text' => '1', 'right_text' => 'One'], 'hi' => ['left_text' => '1', 'right_text' => 'एक']]],
                    ['pair_key' => 'p2', 'translations' => ['en' => ['left_text' => '2', 'right_text' => 'Two'], 'hi' => ['left_text' => '2', 'right_text' => 'दो']]],
                ],
            ]);
        $matchRes->assertStatus(201);

        // Preview & test evaluation
        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/questions/' . $mcqId . '/preview', [
                'language' => 'hi',
                'test_answer' => ['selected_option_key' => 'B'],
            ])
            ->assertStatus(200)
            ->assertJsonPath('data.active_language', 'hi')
            ->assertJsonPath('data.test_evaluation.is_correct', true);
    }

    public function test_translation_validation_requires_both_hindi_and_english()
    {
        $token = $this->loginAsTeacher();
        $class1 = SchoolClass::where('grade_number', 1)->firstOrFail();
        $math = Subject::where('code', 'math')->firstOrFail();

        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/questions', [
                'class_id' => $class1->id,
                'subject_id' => $math->id,
                'question_type' => 'true_false',
                'correct_boolean' => true,
                'translations' => [
                    'en' => ['question_text' => 'Only English provided'],
                ],
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['translations.hi.question_text']);
    }

    public function test_unsafe_script_in_interactive_config_is_rejected()
    {
        $token = $this->loginAsTeacher();
        $class1 = SchoolClass::where('grade_number', 1)->firstOrFail();
        $math = Subject::where('code', 'math')->firstOrFail();

        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/questions', [
                'class_id' => $class1->id,
                'subject_id' => $math->id,
                'question_type' => 'interactive',
                'translations' => [
                    'en' => ['question_text' => 'Count apples'],
                    'hi' => ['question_text' => 'सेब गिनें'],
                ],
                'interaction' => [
                    'interaction_type' => 'object_counting',
                    'config_json' => [
                        'schema_version' => 1,
                        'interaction_type' => 'object_counting',
                        'objects' => [['id' => 'a1', 'label_en' => '<script>alert(1)</script>']],
                        'answer' => ['type' => 'number', 'correct_value' => 1],
                    ],
                ],
            ])
            ->assertStatus(422);
    }

    public function test_teacher_cannot_edit_another_teachers_question()
    {
        $token = $this->loginAsTeacher();
        $class1 = SchoolClass::where('grade_number', 1)->firstOrFail();
        $math = Subject::where('code', 'math')->firstOrFail();

        $res = $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/questions', [
                'class_id' => $class1->id,
                'subject_id' => $math->id,
                'question_type' => 'true_false',
                'correct_boolean' => false,
                'translations' => [
                    'en' => ['question_text' => '2 + 2 = 5'],
                    'hi' => ['question_text' => '2 + 2 = 5'],
                ],
            ]);
        $questionId = $res->json('data.id');

        $otherTeacher = User::create([
            'name' => 'Second Teacher',
            'email' => 'teacher2@kidslearning.local',
            'primary_role' => User::ROLE_TEACHER,
            'is_active' => true,
            'password' => Hash::make('Secret123!'),
        ]);
        $otherTeacher->roles()->attach(Role::where('slug', 'teacher')->first()->id);
        $otherToken = $otherTeacher->createToken('test')->plainTextToken;

        $this->app->forgetInstance('auth');

        $this->withHeader('Authorization', 'Bearer ' . $otherToken)
            ->putJson('/api/v1/questions/' . $questionId, [
                'difficulty' => 'hard',
            ])
            ->assertStatus(403);
    }

    public function test_sample_question_seeder_populates_60_bilingual_questions()
    {
        $this->seed(\SampleQuestionSeeder::class);

        $this->assertGreaterThanOrEqual(60, Question::count());
        $this->assertEquals(20, Question::where('question_type', 'mcq')->count());
        $this->assertEquals(10, Question::where('question_type', 'true_false')->count());
        $this->assertEquals(10, Question::where('question_type', 'fill_blank')->count());
        $this->assertEquals(10, Question::where('question_type', 'matching')->count());
        $this->assertGreaterThanOrEqual(10, Question::where('question_type', 'interactive')->count());
    }
}
