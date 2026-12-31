<?php

use App\Models\SchoolClass;
use App\Models\Subject;
use App\Models\Topic;
use Illuminate\Database\Seeder;

class AcademicSeeder extends Seeder
{
    public function run()
    {
        $hindiNumerals = [
            1 => 'कक्षा 1',
            2 => 'कक्षा 2',
            3 => 'कक्षा 3',
            4 => 'कक्षा 4',
            5 => 'कक्षा 5',
            6 => 'कक्षा 6',
            7 => 'कक्षा 7',
            8 => 'कक्षा 8',
        ];

        $classes = [];
        for ($grade = 1; $grade <= 8; $grade++) {
            $classes[$grade] = SchoolClass::updateOrCreate(
                ['grade_number' => $grade],
                [
                    'code' => 'class_' . $grade,
                    'name_en' => 'Class ' . $grade,
                    'name_hi' => $hindiNumerals[$grade],
                    'description_en' => 'Interactive curriculum for Grade ' . $grade,
                    'description_hi' => $hindiNumerals[$grade] . ' के लिए इंटरैक्टिव पाठ्यक्रम',
                    'sort_order' => $grade,
                    'is_active' => true,
                ]
            );
        }

        $subjectsData = [
            [
                'code' => 'math',
                'name_en' => 'Mathematics',
                'name_hi' => 'गणित',
                'description_en' => 'Numbers, arithmetic, geometry, and problem solving',
                'description_hi' => 'संख्याएँ, अंकगणित, ज्यामिति और समस्या समाधान',
                'icon_key' => 'calculator',
                'color_hex' => '#4F46E5',
                'sort_order' => 1,
                'topics' => [
                    ['code' => 'numbers_counting', 'name_en' => 'Numbers & Counting', 'name_hi' => 'संख्याएँ और गिनती'],
                    ['code' => 'arithmetic_operations', 'name_en' => 'Addition, Subtraction & Operations', 'name_hi' => 'जोड़, घटाव और संक्रियाएँ'],
                    ['code' => 'patterns_geometry', 'name_en' => 'Shapes, Patterns & Fractions', 'name_hi' => 'आकृतियाँ, पैटर्न और भिन्न'],
                ],
            ],
            [
                'code' => 'english',
                'name_en' => 'English',
                'name_hi' => 'अंग्रेज़ी',
                'description_en' => 'Vocabulary, grammar, reading comprehension',
                'description_hi' => 'शब्दावली, व्याकरण और पठन समझ',
                'icon_key' => 'book_open',
                'color_hex' => '#0EA5E9',
                'sort_order' => 2,
                'topics' => [
                    ['code' => 'vocabulary_spelling', 'name_en' => 'Vocabulary & Spelling', 'name_hi' => 'शब्दावली और वर्तनी'],
                    ['code' => 'grammar_basics', 'name_en' => 'Grammar & Sentences', 'name_hi' => 'व्याकरण और वाक्य'],
                    ['code' => 'opposites_synonyms', 'name_en' => 'Opposites & Synonyms', 'name_hi' => 'विलोम और समानार्थी शब्द'],
                ],
            ],
            [
                'code' => 'hindi',
                'name_en' => 'Hindi',
                'name_hi' => 'हिन्दी',
                'description_en' => 'Hindi varnamala, vyakaran, and vocabulary',
                'description_hi' => 'हिन्दी वर्णमाला, व्याकरण और शब्द ज्ञान',
                'icon_key' => 'languages',
                'color_hex' => '#F97316',
                'sort_order' => 3,
                'topics' => [
                    ['code' => 'varnamala_matra', 'name_en' => 'Varnamala & Matra', 'name_hi' => 'वर्णमाला और मात्राएँ'],
                    ['code' => 'hindi_vyakaran', 'name_en' => 'Hindi Grammar', 'name_hi' => 'हिन्दी व्याकरण'],
                    ['code' => 'shabd_bhandar', 'name_en' => 'Words & Meanings', 'name_hi' => 'शब्द भंडार और अर्थ'],
                ],
            ],
            [
                'code' => 'science',
                'name_en' => 'Science & EVS',
                'name_hi' => 'विज्ञान और पर्यावरण',
                'description_en' => 'Nature, plants, animals, matter, and universe',
                'description_hi' => 'प्रकृति, पौधे, जानवर, पदार्थ और ब्रह्मांड',
                'icon_key' => 'flask',
                'color_hex' => '#10B981',
                'sort_order' => 4,
                'topics' => [
                    ['code' => 'plants_animals', 'name_en' => 'Plants & Animals', 'name_hi' => 'पौधे और जानवर'],
                    ['code' => 'earth_space', 'name_en' => 'Earth, Water & Space', 'name_hi' => 'पृथ्वी, जल और अंतरिक्ष'],
                    ['code' => 'human_body_matter', 'name_en' => 'Human Body & Matter', 'name_hi' => 'मानव शरीर और पदार्थ'],
                ],
            ],
            [
                'code' => 'logic',
                'name_en' => 'General Knowledge & Logic',
                'name_hi' => 'सामान्य ज्ञान और तर्क',
                'description_en' => 'Puzzles, sequences, India & world facts',
                'description_hi' => 'पहेलियाँ, अनुक्रम, भारत और विश्व तथ्य',
                'icon_key' => 'sparkles',
                'color_hex' => '#8B5CF6',
                'sort_order' => 5,
                'topics' => [
                    ['code' => 'visual_puzzles', 'name_en' => 'Visual & Sequence Puzzles', 'name_hi' => 'दृश्य और अनुक्रम पहेलियाँ'],
                    ['code' => 'india_heritage', 'name_en' => 'Our India & Culture', 'name_hi' => 'हमारा भारत और संस्कृति'],
                    ['code' => 'everyday_logic', 'name_en' => 'Everyday Logic & Time', 'name_hi' => 'दैनिक तर्क और समय'],
                ],
            ],
        ];

        foreach ($subjectsData as $subjectItem) {
            $topics = $subjectItem['topics'];
            unset($subjectItem['topics']);
            $subjectItem['is_active'] = true;

            $subject = Subject::updateOrCreate(
                ['code' => $subjectItem['code']],
                $subjectItem
            );

            foreach ($classes as $grade => $schoolClass) {
                foreach ($topics as $idx => $topicItem) {
                    Topic::updateOrCreate(
                        [
                            'class_id' => $schoolClass->id,
                            'subject_id' => $subject->id,
                            'code' => $topicItem['code'],
                        ],
                        [
                            'name_en' => $topicItem['name_en'],
                            'name_hi' => $topicItem['name_hi'],
                            'sort_order' => $idx + 1,
                            'is_active' => true,
                        ]
                    );
                }
            }
        }
    }
}
