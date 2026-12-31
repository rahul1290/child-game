<?php

use App\Models\Character;
use App\Models\CharacterAnimation;
use App\Models\CharacterMessageTranslation;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Storage;

class CharacterSeeder extends Seeder
{
    public function run()
    {
        $milo = Character::updateOrCreate(
            ['slug' => 'milo'],
            [
                'name_en' => 'Milo',
                'name_hi' => 'माइलो',
                'description_en' => 'Friendly owl explorer who guides children through every learning adventure.',
                'description_hi' => 'प्यारा उल्लू दोस्त जो बच्चों को हर सीखने की यात्रा में मदद करता है।',
                'default_avatar_path' => 'characters/milo/idle.json',
                'is_active' => true,
            ]
        );

        $states = [
            'idle' => '#4F46E5',
            'wave' => '#0EA5E9',
            'talking' => '#6366F1',
            'thinking' => '#F59E0B',
            'happy' => '#10B981',
            'encouraging' => '#F97316',
            'celebrating' => '#EC4899',
        ];

        foreach ($states as $state => $colorHex) {
            $relativePath = 'characters/milo/' . $state . '.json';
            $lottieStub = json_encode([
                'v' => '5.7.4',
                'fr' => 30,
                'ip' => 0,
                'op' => 60,
                'w' => 200,
                'h' => 200,
                'nm' => 'milo_' . $state,
                'ddd' => 0,
                'assets' => [],
                'layers' => [
                    [
                        'ddd' => 0,
                        'ind' => 1,
                        'ty' => 4,
                        'nm' => 'MiloBody',
                        'sr' => 1,
                        'ks' => [
                            'o' => ['a' => 0, 'k' => 100],
                            'p' => ['a' => 0, 'k' => [100, 100, 0]],
                            's' => ['a' => 0, 'k' => [100, 100, 100]],
                        ],
                        'shapes' => [
                            ['ty' => 'el', 'p' => ['a' => 0, 'k' => [0, 0]], 's' => ['a' => 0, 'k' => [120, 120]], 'nm' => 'Circle'],
                            ['ty' => 'fl', 'c' => ['a' => 0, 'k' => [0.31, 0.27, 0.9, 1]], 'o' => ['a' => 0, 'k' => 100], 'nm' => 'Fill'],
                        ],
                        'ip' => 0,
                        'op' => 60,
                        'st' => 0,
                    ],
                ],
            ]);

            Storage::disk('public')->put($relativePath, $lottieStub);
            $checksum = hash('sha256', $lottieStub);

            CharacterAnimation::updateOrCreate(
                [
                    'character_id' => $milo->id,
                    'state_key' => $state,
                    'format' => 'lottie',
                ],
                [
                    'file_path' => $relativePath,
                    'duration_ms' => 2000,
                    'checksum_sha256' => $checksum,
                    'asset_version' => 1,
                    'is_published' => true,
                ]
            );
        }

        $messages = [
            ['greeting', 'en', 'Hi friend! I am Milo! Ready to play and learn?'],
            ['greeting', 'hi', 'नमस्ते दोस्त! मैं माइलो हूँ! खेलने और सीखने के लिए तैयार हैं?'],
            ['question_start', 'en', 'Let us solve this puzzle together!'],
            ['question_start', 'hi', 'आइए मिलकर इस पहेली को हल करें!'],
            ['thinking', 'en', 'Hmm... let me check your answer!'],
            ['thinking', 'hi', 'हम्म... आइए आपका उत्तर देखते हैं!'],
            ['correct', 'en', 'Hooray! Brilliant job, superstar!'],
            ['correct', 'hi', 'वाह! बहुत बढ़िया, शाबाश!'],
            ['incorrect', 'en', 'Nice try! Let us give it another go together!'],
            ['incorrect', 'hi', 'अच्छा प्रयास! आइए मिलकर फिर से कोशिश करें!'],
            ['level_complete', 'en', 'Amazing! You completed the adventure and earned stars!'],
            ['level_complete', 'hi', 'शानदार! आपने यह रोमांच पूरा कर लिया और तारे जीते!'],
        ];

        foreach ($messages as $m) {
            CharacterMessageTranslation::updateOrCreate(
                [
                    'character_id' => $milo->id,
                    'event_key' => $m[0],
                    'language_code' => $m[1],
                ],
                [
                    'message_text' => $m[2],
                ]
            );
        }
    }
}
