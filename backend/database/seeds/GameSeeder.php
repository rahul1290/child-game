<?php

use App\Models\Game;
use Illuminate\Database\Seeder;

class GameSeeder extends Seeder
{
    public function run()
    {
        $games = [
            [
                'slug' => 'math_challenge',
                'name_en' => 'Math Challenge',
                'name_hi' => 'गणित चुनौती',
                'description_en' => 'Fun addition, subtraction, multiplication, division, patterns, and math blocks.',
                'description_hi' => 'मज़ेदार जोड़, घटाव, गुणा, भाग, पैटर्न और गणित ब्लॉक।',
                'game_engine_type' => 'math_challenge',
                'config_json' => [
                    'subject_codes' => ['math'],
                    'supported_question_types' => ['mcq', 'true_false', 'fill_blank', 'interactive'],
                    'supported_interaction_types' => ['math_blocks', 'object_counting', 'sequence_puzzle'],
                    'questions_per_round' => 5,
                    'stars_per_correct' => 1,
                    'bonus_star_on_perfect' => true,
                    'themes' => ['space_numbers', 'block_tower'],
                ],
                'icon_key' => 'calculator',
                'is_active' => true,
                'sort_order' => 1,
            ],
            [
                'slug' => 'learning_adventure',
                'name_en' => 'Learning Adventure',
                'name_hi' => 'सीखने का रोमांच',
                'description_en' => 'Explore counting, animal matching, shapes, puzzles, and Milo story quizzes.',
                'description_hi' => 'गिनती, जानवर मिलान, आकृतियाँ, पहेलियाँ और माइलो कहानी प्रश्नोत्तरी।',
                'game_engine_type' => 'learning_adventure',
                'config_json' => [
                    'subject_codes' => ['science', 'english', 'hindi', 'logic', 'math'],
                    'supported_question_types' => ['mcq', 'true_false', 'fill_blank', 'matching', 'interactive'],
                    'supported_interaction_types' => [
                        'object_counting',
                        'drag_drop',
                        'sequence_puzzle',
                        'interactive_matching',
                        'object_exploration',
                        'character_quiz',
                    ],
                    'questions_per_round' => 5,
                    'stars_per_correct' => 1,
                    'bonus_star_on_perfect' => true,
                    'character_slug' => 'milo',
                ],
                'icon_key' => 'compass',
                'is_active' => true,
                'sort_order' => 2,
            ],
        ];

        foreach ($games as $game) {
            Game::updateOrCreate(['slug' => $game['slug']], $game);
        }
    }
}
