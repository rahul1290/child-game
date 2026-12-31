<?php

use App\Models\Question;
use App\Models\SchoolClass;
use App\Models\Subject;
use App\Models\User;
use App\Services\ApprovalService;
use App\Services\PublishingService;
use App\Services\QuestionService;
use Illuminate\Database\Seeder;

class ToddlerQuestionSeeder extends Seeder
{
    public function run()
    {
        if (Question::where('points', 15)->where('question_type', 'mcq')->exists()) {
            return;
        }

        /** @var QuestionService $questionService */
        $questionService = app(QuestionService::class);
        /** @var ApprovalService $approvalService */
        $approvalService = app(ApprovalService::class);
        /** @var PublishingService $publishingService */
        $publishingService = app(PublishingService::class);

        $admin = User::where('primary_role', User::ROLE_ADMIN)->firstOrFail();
        $classes = SchoolClass::orderBy('grade_number')->get()->keyBy('grade_number');
        $subjects = Subject::all()->keyBy('code');

        $created = [];

        // Visual Toddler Picture-MCQs across Levels 1-4 (ages 2-5)
        $toddlerMcqs = [
            [1, 'logic', 'Tap the YELLOW fruit!', 'पीला फल चुनें!', 'Bananas are bright yellow!', 'केला पीले रंग का होता है!', [
                ['Banana', 'केला', true],
                ['Apple', 'सेब', false],
            ]],
            [1, 'science', 'Which animal says "Moo"?', 'कौन सा जानवर "मूँ" बोलता है?', 'A cow says Moo!', 'गाय "मूँ" बोलती है!', [
                ['Cow', 'गाय', true],
                ['Lion', 'शेर', false],
            ]],
            [1, 'english', 'Which one is a RED Apple?', 'लाल सेब कौन सा है?', 'Apples are crunchy and red!', 'सेब लाल और मीठा होता है!', [
                ['Apple', 'सेब', true],
                ['Mango', 'आम', false],
            ]],
            [2, 'math', 'How many stars? ⭐ ⭐', 'कितने तारे हैं? ⭐ ⭐', '1, 2! There are 2 stars!', '1, 2! यहाँ 2 तारे हैं!', [
                ['2', '2', true],
                ['4', '4', false],
            ]],
            [2, 'hindi', '"अ" से क्या शुरू होता है?', '"अ" से कौन सा फल शुरू होता है?', 'अ से अनार (या अमरूद)!', 'अ से अनार होता है!', [
                ['अनार (Pomegranate)', 'अनार', true],
                ['आम (Mango)', 'आम', false],
            ]],
            [2, 'science', 'Which animal hops and loves carrots?', 'कौन सा जानवर उछलता है और गाजर खाता है?', 'Bunnies hop!', 'खरगोश उछल-उछल कर चलता है!', [
                ['Rabbit', 'खरगोश', true],
                ['Elephant', 'हाथी', false],
            ]],
            [3, 'logic', 'Tap the SUN in the sky!', 'आसमान का सूरज चुनें!', 'The Sun shines in the daytime!', 'सूरज दिन में चमकता है!', [
                ['Sun', 'सूरज', true],
                ['Moon', 'चाँद', false],
            ]],
            [3, 'english', 'A is for...?', 'A से क्या होता है?', 'A is for Apple!', 'A से Apple (सेब) होता है!', [
                ['Apple', 'सेब', true],
                ['Banana', 'केला', false],
            ]],
            [4, 'math', 'Which shape is round like a ball?', 'गेंद जैसा गोल आकार कौन सा है?', 'A Circle is round!', 'वृत्त गोल होता है!', [
                ['Circle', 'वृत्त', true],
                ['Triangle', 'त्रिभुज', false],
            ]],
        ];

        foreach ($toddlerMcqs as $item) {
            [$grade, $subj, $qEn, $qHi, $expEn, $expHi, $optsRaw] = $item;
            $options = [];
            foreach ($optsRaw as $idx => $o) {
                $options[] = [
                    'option_key' => chr(65 + $idx),
                    'sort_order' => $idx + 1,
                    'is_correct' => $o[2],
                    'translations' => ['en' => $o[0], 'hi' => $o[1]],
                ];
            }
            $created[] = $questionService->create([
                'class_id' => $classes[$grade]->id,
                'subject_id' => $subjects[$subj]->id,
                'question_type' => Question::TYPE_MCQ,
                'difficulty' => 'easy',
                'points' => 15,
                'translations' => [
                    'en' => ['question_text' => $qEn, 'explanation_text' => $expEn, 'hint_text' => 'Tap the picture!'],
                    'hi' => ['question_text' => $qHi, 'explanation_text' => $expHi, 'hint_text' => 'चित्र पर टैप करें!'],
                ],
                'options' => $options,
            ], $admin);
        }

        // Visual Toddler Interactive Games for Levels 1-4
        $toddlerInteractive = [
            [1, 'math', 'Tap and count 2 apples!', '2 सेब पर टैप करके गिनें!', 'object_counting', [
                'schema_version' => 1, 'interaction_type' => 'object_counting', 'renderer_version' => 1,
                'objects' => [
                    ['id' => 't_a1', 'asset_key' => 'red_apple', 'position' => ['x' => 80, 'y' => 120], 'interactive' => true],
                    ['id' => 't_a2', 'asset_key' => 'red_apple', 'position' => ['x' => 200, 'y' => 120], 'interactive' => true],
                ],
                'answer' => ['type' => 'number', 'correct_value' => 2],
            ]],
            [2, 'math', 'Tap and count 3 bright stars!', '3 चमकते तारे गिनें!', 'object_counting', [
                'schema_version' => 1, 'interaction_type' => 'object_counting', 'renderer_version' => 1,
                'objects' => [
                    ['id' => 't_s1', 'asset_key' => 'shape_star', 'position' => ['x' => 50, 'y' => 120], 'interactive' => true],
                    ['id' => 't_s2', 'asset_key' => 'shape_star', 'position' => ['x' => 150, 'y' => 120], 'interactive' => true],
                    ['id' => 't_s3', 'asset_key' => 'shape_star', 'position' => ['x' => 250, 'y' => 120], 'interactive' => true],
                ],
                'answer' => ['type' => 'number', 'correct_value' => 3],
            ]],
            [3, 'science', 'Tap the LION!', 'शेर (Lion) पर टैप करें!', 'object_exploration', [
                'schema_version' => 1, 'interaction_type' => 'object_exploration', 'renderer_version' => 1,
                'hotspots' => [
                    ['id' => 'spot_lion', 'asset_key' => 'lion', 'label_en' => 'Lion', 'label_hi' => 'शेर', 'position' => ['x' => 70, 'y' => 120]],
                    ['id' => 'spot_apple', 'asset_key' => 'red_apple', 'label_en' => 'Apple', 'label_hi' => 'सेब', 'position' => ['x' => 210, 'y' => 120]],
                ],
                'answer' => ['type' => 'selection', 'target_ids' => ['spot_lion']],
            ]],
            [4, 'english', 'Milo asks: Which one is a MANGO?', 'माइलो पूछता है: इनमें से आम कौन सा है?', 'character_quiz', [
                'schema_version' => 1, 'interaction_type' => 'character_quiz', 'renderer_version' => 1,
                'character_slug' => 'milo',
                'choices' => [
                    ['id' => 'm_mango', 'asset_key' => 'mango', 'label_en' => 'Mango', 'label_hi' => 'आम'],
                    ['id' => 'm_ele', 'asset_key' => 'elephant', 'label_en' => 'Elephant', 'label_hi' => 'हाथी'],
                ],
                'answer' => ['type' => 'choice', 'correct_choice_id' => 'm_mango'],
            ]],
            [4, 'hindi', 'अक्षरों और चित्रों को मिलाएँ!', 'फल और नाम मिलाएँ!', 'interactive_matching', [
                'schema_version' => 1, 'interaction_type' => 'interactive_matching', 'renderer_version' => 1,
                'left_items' => [
                    ['id' => 'th_1', 'label_en' => '🍎', 'label_hi' => '🍎', 'asset_key' => 'red_apple'],
                    ['id' => 'th_2', 'label_en' => '🦁', 'label_hi' => '🦁', 'asset_key' => 'lion'],
                ],
                'right_items' => [
                    ['id' => 'thr_2', 'label_en' => 'Lion', 'label_hi' => 'शेर'],
                    ['id' => 'thr_1', 'label_en' => 'Apple', 'label_hi' => 'सेब'],
                ],
                'answer' => ['type' => 'pairs', 'pairs' => ['th_1' => 'thr_1', 'th_2' => 'thr_2']],
            ]],
        ];

        foreach ($toddlerInteractive as $iq) {
            [$grade, $subj, $qEn, $qHi, $typeSlug, $config] = $iq;
            $created[] = $questionService->create([
                'class_id' => $classes[$grade]->id,
                'subject_id' => $subjects[$subj]->id,
                'question_type' => Question::TYPE_INTERACTIVE,
                'difficulty' => 'easy',
                'points' => 20,
                'translations' => [
                    'en' => ['question_text' => $qEn],
                    'hi' => ['question_text' => $qHi],
                ],
                'interaction' => [
                    'interaction_type' => $typeSlug,
                    'config_json' => $config,
                ],
            ], $admin);
        }

        foreach ($created as $q) {
            $q->update(['status' => Question::STATUS_PENDING]);
            $approvalService->approve($q->fresh(), $admin, 'Toddler curriculum approved');
        }

        if (!empty($created)) {
            $publishingService->publishRelease(
                $admin,
                collect($created)->pluck('id')->all(),
                'Toddler Early Learning Pack'
            );
        }
    }
}
