<?php

use App\Models\Question;
use App\Models\SchoolClass;
use App\Models\Subject;
use App\Models\Topic;
use App\Models\User;
use App\Services\QuestionService;
use Illuminate\Database\Seeder;

class SampleQuestionSeeder extends Seeder
{
    public function run()
    {
        if (Question::count() >= 60) {
            return;
        }

        /** @var QuestionService $questionService */
        $questionService = app(QuestionService::class);

        $author = User::where('primary_role', User::ROLE_ADMIN)->first()
            ?: User::where('primary_role', User::ROLE_TEACHER)->firstOrFail();

        $classes = SchoolClass::orderBy('grade_number')->get()->keyBy('grade_number');
        $subjects = Subject::all()->keyBy('code');

        $topicFor = function ($grade, $subjectCode) use ($classes, $subjects) {
            $topic = Topic::where('class_id', $classes[$grade]->id)
                ->where('subject_id', $subjects[$subjectCode]->id)
                ->first();
            return $topic ? $topic->id : null;
        };

        // 1. 20 Sample MCQs across Classes 1-8 and 5 Subjects
        $mcqs = [
            [1, 'math', 'easy', 'What comes right after 9?', '9 के ठीक बाद क्या आता है?', 'Adding 1 to 9 gives 10.', '9 में 1 जोड़ने पर 10 मिलता है।', ['8', '8'], ['10', '10', true], ['7', '7'], ['11', '11']],
            [1, 'math', 'easy', 'How many sides does a triangle have?', 'त्रिभुज की कितनी भुजाएँ होती हैं?', 'A triangle always has 3 sides.', 'त्रिभुज में हमेशा 3 भुजाएँ होती हैं।', ['2', '2'], ['3', '3', true], ['4', '4'], ['5', '5']],
            [1, 'science', 'easy', 'Which animal is known as the King of the Jungle?', 'किस जानवर को जंगल का राजा कहा जाता है?', 'The lion is called the King of the Jungle.', 'शेर को जंगल का राजा कहा जाता है।', ['Lion', 'शेर', true], ['Rabbit', 'खरगोश'], ['Cow', 'गाय'], ['Deer', 'हिरण']],
            [1, 'english', 'easy', 'What is the opposite of "Hot"?', '"Hot" (गरम) का विलोम शब्द क्या है?', 'Cold is the opposite of Hot.', 'Cold (ठंडा), Hot (गरम) का विलोम है।', ['Warm', 'गुनगुना'], ['Cold', 'ठंडा', true], ['Fast', 'तेज़'], ['Big', 'बड़ा']],
            [2, 'math', 'easy', 'What is 15 + 12?', '15 + 12 कितना होता है?', '15 + 12 = 27.', '15 में 12 जोड़ने पर 27 आता है।', ['25', '25'], ['27', '27', true], ['28', '28'], ['30', '30']],
            [2, 'hindi', 'easy', '"सूरज" का पर्यायवाची शब्द कौन सा है?', '"सूरज" का पर्यायवाची शब्द कौन सा है?', 'सूर्य, सूरज का पर्यायवाची शब्द है।', 'सूर्य, सूरज का पर्यायवाची शब्द है।', ['चाँद', 'चाँद'], ['सूर्य', 'सूर्य', true], ['तारा', 'तारा'], ['बादल', 'बादल']],
            [2, 'science', 'easy', 'Which part of a plant grows under the soil?', 'पौधे का कौन सा भाग मिट्टी के नीचे उगता है?', 'Roots grow under the soil to absorb water.', 'जड़ मिट्टी के नीचे उगती है और पानी सोखती है।', ['Leaf', 'पत्ती'], ['Root', 'जड़', true], ['Flower', 'फूल'], ['Fruit', 'फल']],
            [3, 'math', 'medium', 'What is 7 × 6?', '7 × 6 कितना होता है?', '7 multiplied by 6 equals 42.', '7 को 6 से गुणा करने पर 42 आता है।', ['36', '36'], ['42', '42', true], ['48', '48'], ['49', '49']],
            [3, 'english', 'easy', 'Which word is a noun?', 'इनमें से कौन सा शब्द संज्ञा (Noun) है?', 'School is the name of a place, so it is a noun.', 'School एक स्थान का नाम है, इसलिए यह संज्ञा है।', ['Run', 'दौड़ना'], ['School', 'विद्यालय', true], ['Happy', 'खुश'], ['Quickly', 'जल्दी से']],
            [3, 'logic', 'easy', 'Which is the national bird of India?', 'भारत का राष्ट्रीय पक्षी कौन सा है?', 'The Peacock is the national bird of India.', 'मोर भारत का राष्ट्रीय पक्षी है।', ['Sparrow', 'गौरैया'], ['Peacock', 'मोर', true], ['Crow', 'कौवा'], ['Eagle', 'बाज़']],
            [4, 'math', 'medium', 'What is 144 ÷ 12?', '144 ÷ 12 कितना होता है?', '12 × 12 = 144, so 144 ÷ 12 = 12.', '12 × 12 = 144, इसलिए 144 ÷ 12 = 12।', ['10', '10'], ['11', '11'], ['12', '12', true], ['14', '14']],
            [4, 'science', 'medium', 'Which gas do plants absorb from air for photosynthesis?', 'प्रकाश संश्लेषण के लिए पौधे हवा से कौन सी गैस लेते हैं?', 'Plants take in Carbon Dioxide to make food.', 'पौधे भोजन बनाने के लिए कार्बन डाइऑक्साइड लेते हैं।', ['Oxygen', 'ऑक्सीजन'], ['Carbon Dioxide', 'कार्बन डाइऑक्साइड', true], ['Nitrogen', 'नाइट्रोजन'], ['Helium', 'हीलियम']],
            [4, 'hindi', 'medium', '"अच्छा" शब्द का विलोम क्या है?', '"अच्छा" शब्द का विलोम क्या है?', 'अच्छा का विलोम शब्द बुरा होता है।', 'अच्छा का विलोम शब्द बुरा होता है।', ['सुंदर', 'सुंदर'], ['बुरा', 'बुरा', true], ['नया', 'नया'], ['बड़ा', 'बड़ा']],
            [5, 'math', 'medium', 'Which fraction is equal to one-half?', 'कौन सा भिन्न आधे के बराबर है?', '2/4 simplifies to 1/2.', '2/4 को सरल करने पर 1/2 मिलता है।', ['1/3', '1/3'], ['2/4', '2/4', true], ['3/4', '3/4'], ['2/5', '2/5']],
            [5, 'science', 'medium', 'Which planet is closest to the Sun?', 'सूर्य के सबसे निकट कौन सा ग्रह है?', 'Mercury is the closest planet to the Sun.', 'बुध ग्रह सूर्य के सबसे नजदीक है।', ['Venus', 'शुक्र'], ['Mercury', 'बुध', true], ['Earth', 'पृथ्वी'], ['Mars', 'मंगल']],
            [6, 'math', 'medium', 'What is the perimeter of a square with side 9 cm?', '9 सेमी भुजा वाले वर्ग का परिमाप क्या है?', 'Perimeter = 4 × side = 4 × 9 = 36 cm.', 'परिमाप = 4 × भुजा = 4 × 9 = 36 सेमी।', ['18 cm', '18 सेमी'], ['27 cm', '27 सेमी'], ['36 cm', '36 सेमी', true], ['81 cm', '81 सेमी']],
            [6, 'science', 'medium', 'What is the boiling point of pure water at sea level?', 'समुद्र तल पर शुद्ध पानी का क्वथनांक क्या है?', 'Pure water boils at 100°C.', 'शुद्ध पानी 100°C पर उबलता है।', ['0°C', '0°C'], ['50°C', '50°C'], ['100°C', '100°C', true], ['120°C', '120°C']],
            [7, 'math', 'hard', 'If 3x + 5 = 20, what is the value of x?', 'यदि 3x + 5 = 20 है, तो x का मान क्या है?', '3x = 15, so x = 5.', '3x = 15, इसलिए x = 5।', ['3', '3'], ['4', '4'], ['5', '5', true], ['6', '6']],
            [7, 'english', 'medium', 'Choose the correct past tense of "Write".', '"Write" का सही भूतकाल (Past Tense) चुनें।', 'Wrote is the simple past form of write.', 'Wrote, write का भूतकाल रूप है।', ['Writed', 'Writed'], ['Wrote', 'Wrote', true], ['Written', 'Written'], ['Writing', 'Writing']],
            [8, 'math', 'hard', 'What is the square root of 225?', '225 का वर्गमूल क्या है?', '15 × 15 = 225.', '15 × 15 = 225।', ['13', '13'], ['14', '14'], ['15', '15', true], ['16', '16']],
        ];

        foreach ($mcqs as $m) {
            [$grade, $subj, $diff, $qEn, $qHi, $expEn, $expHi, $o1, $o2, $o3, $o4] = $m;
            $rawOpts = [$o1, $o2, $o3, $o4];
            $options = [];
            foreach ($rawOpts as $idx => $opt) {
                $options[] = [
                    'option_key' => chr(65 + $idx),
                    'sort_order' => $idx + 1,
                    'is_correct' => !empty($opt[2]),
                    'translations' => ['en' => $opt[0], 'hi' => $opt[1]],
                ];
            }
            $questionService->create([
                'class_id' => $classes[$grade]->id,
                'subject_id' => $subjects[$subj]->id,
                'topic_id' => $topicFor($grade, $subj),
                'question_type' => Question::TYPE_MCQ,
                'difficulty' => $diff,
                'points' => 10,
                'translations' => [
                    'en' => ['question_text' => $qEn, 'explanation_text' => $expEn],
                    'hi' => ['question_text' => $qHi, 'explanation_text' => $expHi],
                ],
                'options' => $options,
            ], $author);
        }

        // 2. 10 True/False Questions
        $tfList = [
            [1, 'math', 'easy', '2 + 3 equals 5.', '2 + 3 बराबर 5 होता है।', true],
            [1, 'science', 'easy', 'Fish can breathe underwater using gills.', 'मछली गलफड़ों की मदद से पानी के अंदर सांस लेती है।', true],
            [2, 'math', 'easy', 'A square has 5 corners.', 'एक वर्ग के 5 कोने होते हैं।', false],
            [2, 'logic', 'easy', 'There are 7 days in a week.', 'एक सप्ताह में 7 दिन होते हैं।', true],
            [3, 'science', 'easy', 'The Sun revolves around the Earth.', 'सूर्य पृथ्वी के चारों ओर घूमता है।', false],
            [4, 'math', 'medium', 'Every even number is divisible by 2.', 'प्रत्येक सम संख्या 2 से विभाज्य होती है।', true],
            [5, 'english', 'easy', '"Apple" starts with a vowel.', '"Apple" शब्द एक स्वर (vowel) से शुरू होता है।', true],
            [6, 'science', 'medium', 'Sound travels faster than light.', 'ध्वनि प्रकाश से तेज़ चलती है।', false],
            [7, 'math', 'medium', 'The sum of angles in a triangle is 180 degrees.', 'त्रिभुज के तीनों कोणों का योग 180 अंश होता है।', true],
            [8, 'logic', 'medium', 'New Delhi is the capital of India.', 'नई दिल्ली भारत की राजधानी है।', true],
        ];

        foreach ($tfList as $tf) {
            [$grade, $subj, $diff, $qEn, $qHi, $ans] = $tf;
            $questionService->create([
                'class_id' => $classes[$grade]->id,
                'subject_id' => $subjects[$subj]->id,
                'topic_id' => $topicFor($grade, $subj),
                'question_type' => Question::TYPE_TRUE_FALSE,
                'difficulty' => $diff,
                'points' => 10,
                'correct_boolean' => $ans,
                'translations' => [
                    'en' => ['question_text' => $qEn],
                    'hi' => ['question_text' => $qHi],
                ],
            ], $author);
        }

        // 3. 10 Fill in the Blanks Questions
        $fillList = [
            [1, 'math', 'easy', '5 + ___ = 8', '5 + ___ = 8', ['3']],
            [1, 'english', 'easy', 'A for ___ (red fruit)', 'A for ___ (लाल फल)', ['Apple', 'apple']],
            [2, 'math', 'easy', '10 - 4 = ___', '10 - 4 = ___', ['6']],
            [2, 'science', 'easy', 'Plants need sunlight and ___ to grow.', 'पौधों को बढ़ने के लिए धूप और ___ की आवश्यकता होती है।', ['water', 'पानी']],
            [3, 'math', 'medium', '9 × 5 = ___', '9 × 5 = ___', ['45']],
            [4, 'logic', 'easy', 'There are ___ months in a year.', 'एक वर्ष में ___ महीने होते हैं।', ['12']],
            [5, 'math', 'medium', 'Half of 50 is ___.', '50 का आधा ___ होता है।', ['25']],
            [6, 'english', 'medium', 'The plural of "Child" is ___.', '"Child" का बहुवचन ___ है।', ['Children', 'children']],
            [7, 'math', 'hard', '25% of 100 is ___.', '100 का 25% ___ होता है।', ['25']],
            [8, 'math', 'hard', 'The cube of 3 is ___.', '3 का घन ___ होता है।', ['27']],
        ];

        foreach ($fillList as $fb) {
            [$grade, $subj, $diff, $qEn, $qHi, $answers] = $fb;
            $questionService->create([
                'class_id' => $classes[$grade]->id,
                'subject_id' => $subjects[$subj]->id,
                'topic_id' => $topicFor($grade, $subj),
                'question_type' => Question::TYPE_FILL_BLANK,
                'difficulty' => $diff,
                'points' => 10,
                'translations' => [
                    'en' => ['question_text' => $qEn],
                    'hi' => ['question_text' => $qHi],
                ],
                'blanks' => [
                    [
                        'blank_key' => 'blank_1',
                        'blank_index' => 1,
                        'case_sensitive' => false,
                        'accepted_answers' => $answers,
                    ],
                ],
            ], $author);
        }

        // 4. 10 Matching Questions
        $matchingList = [
            [1, 'science', 'easy', 'Match animals with their sounds.', 'जानवरों को उनकी आवाज़ से मिलाएँ।', [['Dog', 'Bark', 'कुत्ता', 'भौंकना'], ['Cat', 'Meow', 'बिल्ली', 'म्याऊँ'], ['Cow', 'Moo', 'गाय', 'रंभाना']]],
            [1, 'math', 'easy', 'Match numbers with words.', 'संख्याओं को शब्दों से मिलाएँ।', [['1', 'One', '1', 'एक'], ['2', 'Two', '2', 'दो'], ['3', 'Three', '3', 'तीन']]],
            [2, 'english', 'easy', 'Match opposite words.', 'विलोम शब्दों का मिलान करें।', [['Big', 'Small', 'बड़ा', 'छोटा'], ['Day', 'Night', 'दिन', 'रात'], ['Up', 'Down', 'ऊपर', 'नीचे']]],
            [2, 'science', 'easy', 'Match fruits with their colors.', 'फलों को उनके रंगों से मिलाएँ।', [['Banana', 'Yellow', 'केला', 'पीला'], ['Apple', 'Red', 'सेब', 'लाल'], ['Grapes', 'Green', 'अंगूर', 'हरा']]],
            [3, 'math', 'medium', 'Match multiplication facts.', 'गुणा के तथ्यों को मिलाएँ।', [['2 × 4', '8', '2 × 4', '8'], ['3 × 5', '15', '3 × 5', '15'], ['4 × 6', '24', '4 × 6', '24']]],
            [4, 'logic', 'medium', 'Match Indian states with capitals.', 'भारतीय राज्यों को राजधानियों से मिलाएँ।', [['Maharashtra', 'Mumbai', 'महाराष्ट्र', 'मुंबई'], ['Rajasthan', 'Jaipur', 'राजस्थान', 'जयपुर'], ['Karnataka', 'Bengaluru', 'कर्नाटक', 'बेंगलुरु']]],
            [5, 'science', 'medium', 'Match organs with functions.', 'अंगों को उनके कार्यों से मिलाएँ।', [['Heart', 'Pumps blood', 'हृदय', 'रक्त पंप करना'], ['Lungs', 'Breathing', 'फेफड़े', 'साँस लेना'], ['Stomach', 'Digestion', 'पेट', 'पाचन']]],
            [6, 'math', 'medium', 'Match shapes with sides.', 'आकृतियों को भुजाओं से मिलाएँ।', [['Triangle', '3 sides', 'त्रिभुज', '3 भुजाएँ'], ['Square', '4 sides', 'वर्ग', '4 भुजाएँ'], ['Pentagon', '5 sides', 'पंचभुज', '5 भुजाएँ']]],
            [7, 'science', 'medium', 'Match units with quantities.', 'मात्रकों को राशियों से मिलाएँ।', [['Meter', 'Length', 'मीटर', 'लंबाई'], ['Kilogram', 'Mass', 'किलोग्राम', 'द्रव्यमान'], ['Second', 'Time', 'सेकंड', 'समय']]],
            [8, 'math', 'hard', 'Match numbers with squares.', 'संख्याओं को उनके वर्ग से मिलाएँ।', [['11', '121', '11', '121'], ['12', '144', '12', '144'], ['13', '169', '13', '169']]],
        ];

        foreach ($matchingList as $mt) {
            [$grade, $subj, $diff, $qEn, $qHi, $pairsRaw] = $mt;
            $matches = [];
            foreach ($pairsRaw as $idx => $p) {
                $matches[] = [
                    'pair_key' => 'pair_' . ($idx + 1),
                    'sort_order' => $idx + 1,
                    'translations' => [
                        'en' => ['left_text' => $p[0], 'right_text' => $p[1]],
                        'hi' => ['left_text' => $p[2], 'right_text' => $p[3]],
                    ],
                ];
            }
            $questionService->create([
                'class_id' => $classes[$grade]->id,
                'subject_id' => $subjects[$subj]->id,
                'topic_id' => $topicFor($grade, $subj),
                'question_type' => Question::TYPE_MATCHING,
                'difficulty' => $diff,
                'points' => 15,
                'translations' => [
                    'en' => ['question_text' => $qEn],
                    'hi' => ['question_text' => $qHi],
                ],
                'matches' => $matches,
            ], $author);
        }

        // 5. 10 Interactive Questions covering all 7 interaction types
        $interactiveList = [
            [1, 'math', 'easy', 'Count the red apples!', 'लाल सेब गिनें!', 'object_counting', [
                'schema_version' => 1, 'interaction_type' => 'object_counting', 'renderer_version' => 1,
                'objects' => [
                    ['id' => 'a1', 'asset_key' => 'red_apple', 'position' => ['x' => 40, 'y' => 100], 'interactive' => true],
                    ['id' => 'a2', 'asset_key' => 'red_apple', 'position' => ['x' => 120, 'y' => 100], 'interactive' => true],
                    ['id' => 'a3', 'asset_key' => 'red_apple', 'position' => ['x' => 200, 'y' => 100], 'interactive' => true],
                    ['id' => 'a4', 'asset_key' => 'red_apple', 'position' => ['x' => 80, 'y' => 200], 'interactive' => true],
                    ['id' => 'a5', 'asset_key' => 'red_apple', 'position' => ['x' => 160, 'y' => 200], 'interactive' => true],
                ],
                'answer' => ['type' => 'number', 'correct_value' => 5],
            ]],
            [1, 'math', 'easy', 'Count the bright stars!', 'चमकते तारे गिनें!', 'object_counting', [
                'schema_version' => 1, 'interaction_type' => 'object_counting', 'renderer_version' => 1,
                'objects' => [
                    ['id' => 's1', 'asset_key' => 'shape_star', 'position' => ['x' => 50, 'y' => 110], 'interactive' => true],
                    ['id' => 's2', 'asset_key' => 'shape_star', 'position' => ['x' => 160, 'y' => 110], 'interactive' => true],
                    ['id' => 's3', 'asset_key' => 'shape_star', 'position' => ['x' => 260, 'y' => 110], 'interactive' => true],
                    ['id' => 's4', 'asset_key' => 'shape_star', 'position' => ['x' => 160, 'y' => 220], 'interactive' => true],
                ],
                'answer' => ['type' => 'number', 'correct_value' => 4],
            ]],
            [2, 'science', 'easy', 'Drag the animal and fruit to the right basket.', 'जानवर और फल को सही टोकरी में खींचकर रखें।', 'drag_drop', [
                'schema_version' => 1, 'interaction_type' => 'drag_drop', 'renderer_version' => 1,
                'draggables' => [
                    ['id' => 'd_lion', 'asset_key' => 'lion', 'label_en' => 'Lion', 'label_hi' => 'शेर'],
                    ['id' => 'd_mango', 'asset_key' => 'mango', 'label_en' => 'Mango', 'label_hi' => 'आम'],
                ],
                'drop_zones' => [
                    ['id' => 'z_animal', 'label_en' => 'Animals', 'label_hi' => 'जानवर'],
                    ['id' => 'z_fruit', 'label_en' => 'Fruits', 'label_hi' => 'फल'],
                ],
                'answer' => ['type' => 'mappings', 'mappings' => ['d_lion' => 'z_animal', 'd_mango' => 'z_fruit']],
            ]],
            [2, 'logic', 'easy', 'Arrange the numbers from smallest to largest.', 'संख्याओं को सबसे छोटे से बड़े क्रम में लगाएँ।', 'sequence_puzzle', [
                'schema_version' => 1, 'interaction_type' => 'sequence_puzzle', 'renderer_version' => 1,
                'items' => [
                    ['id' => 'seq_8', 'label_en' => '8', 'label_hi' => '8'],
                    ['id' => 'seq_2', 'label_en' => '2', 'label_hi' => '2'],
                    ['id' => 'seq_5', 'label_en' => '5', 'label_hi' => '5'],
                    ['id' => 'seq_11', 'label_en' => '11', 'label_hi' => '11'],
                ],
                'answer' => ['type' => 'order', 'correct_order' => ['seq_2', 'seq_5', 'seq_8', 'seq_11']],
            ]],
            [3, 'math', 'medium', 'Use the math blocks to add 6 + 4.', '6 + 4 जोड़ने के लिए गणित ब्लॉक का उपयोग करें।', 'math_blocks', [
                'schema_version' => 1, 'interaction_type' => 'math_blocks', 'renderer_version' => 1,
                'expression' => ['left' => 6, 'operator' => '+', 'right' => 4],
                'answer' => ['type' => 'number', 'correct_value' => 10],
            ]],
            [4, 'math', 'medium', 'Use the math blocks to subtract 12 - 5.', '12 - 5 घटाने के लिए गणित ब्लॉक का उपयोग करें।', 'math_blocks', [
                'schema_version' => 1, 'interaction_type' => 'math_blocks', 'renderer_version' => 1,
                'expression' => ['left' => 12, 'operator' => '-', 'right' => 5],
                'answer' => ['type' => 'number', 'correct_value' => 7],
            ]],
            [3, 'logic', 'easy', 'Match each shape to its property.', 'प्रत्येक आकृति को उसके गुण से मिलाएँ।', 'interactive_matching', [
                'schema_version' => 1, 'interaction_type' => 'interactive_matching', 'renderer_version' => 1,
                'left_items' => [
                    ['id' => 'sh_tri', 'label_en' => 'Triangle', 'label_hi' => 'त्रिभुज', 'asset_key' => 'shape_triangle'],
                    ['id' => 'sh_sq', 'label_en' => 'Square', 'label_hi' => 'वर्ग', 'asset_key' => 'shape_square'],
                ],
                'right_items' => [
                    ['id' => 'pr_4', 'label_en' => '4 Equal Sides', 'label_hi' => '4 बराबर भुजाएँ'],
                    ['id' => 'pr_3', 'label_en' => '3 Sides', 'label_hi' => '3 भुजाएँ'],
                ],
                'answer' => ['type' => 'pairs', 'pairs' => ['sh_tri' => 'pr_3', 'sh_sq' => 'pr_4']],
            ]],
            [2, 'science', 'easy', 'Tap all the fruits in the picture!', 'चित्र में सभी फलों पर टैप करें!', 'object_exploration', [
                'schema_version' => 1, 'interaction_type' => 'object_exploration', 'renderer_version' => 1,
                'hotspots' => [
                    ['id' => 'exp_apple', 'asset_key' => 'red_apple', 'label_en' => 'Apple', 'label_hi' => 'सेब', 'position' => ['x' => 50, 'y' => 120]],
                    ['id' => 'exp_lion', 'asset_key' => 'lion', 'label_en' => 'Lion', 'label_hi' => 'शेर', 'position' => ['x' => 170, 'y' => 120]],
                    ['id' => 'exp_mango', 'asset_key' => 'mango', 'label_en' => 'Mango', 'label_hi' => 'आम', 'position' => ['x' => 270, 'y' => 120]],
                ],
                'answer' => ['type' => 'selection', 'target_ids' => ['exp_apple', 'exp_mango']],
            ]],
            [1, 'logic', 'easy', 'Milo asks: Which animal has a long trunk?', 'माइलो पूछता है: किस जानवर की लंबी सूँड़ होती है?', 'character_quiz', [
                'schema_version' => 1, 'interaction_type' => 'character_quiz', 'renderer_version' => 1,
                'character_slug' => 'milo',
                'choices' => [
                    ['id' => 'ch_ele', 'asset_key' => 'elephant', 'label_en' => 'Elephant', 'label_hi' => 'हाथी'],
                    ['id' => 'ch_lion', 'asset_key' => 'lion', 'label_en' => 'Lion', 'label_hi' => 'शेर'],
                ],
                'answer' => ['type' => 'choice', 'correct_choice_id' => 'ch_ele'],
            ]],
            [5, 'science', 'medium', 'Arrange the water cycle stages in order.', 'जल चक्र के चरणों को सही क्रम में लगाएँ।', 'sequence_puzzle', [
                'schema_version' => 1, 'interaction_type' => 'sequence_puzzle', 'renderer_version' => 1,
                'items' => [
                    ['id' => 'wc_rain', 'label_en' => 'Precipitation (Rain)', 'label_hi' => 'वर्षा'],
                    ['id' => 'wc_evap', 'label_en' => 'Evaporation', 'label_hi' => 'वाष्पीकरण'],
                    ['id' => 'wc_cond', 'label_en' => 'Condensation (Clouds)', 'label_hi' => 'संघनन (बादल)'],
                ],
                'answer' => ['type' => 'order', 'correct_order' => ['wc_evap', 'wc_cond', 'wc_rain']],
            ]],
            [1, 'english', 'easy', 'Milo asks: Tap the word that rhymes with "Cat".', 'माइलो पूछता है: "Cat" से तुक मिलने वाला शब्द चुनें।', 'character_quiz', [
                'schema_version' => 1, 'interaction_type' => 'character_quiz', 'renderer_version' => 1,
                'character_slug' => 'milo',
                'choices' => [
                    ['id' => 'en_bat', 'asset_key' => 'shape_star', 'label_en' => 'Bat', 'label_hi' => 'Bat (बल्ला)'],
                    ['id' => 'en_sun', 'asset_key' => 'shape_circle', 'label_en' => 'Sun', 'label_hi' => 'Sun (सूरज)'],
                ],
                'answer' => ['type' => 'choice', 'correct_choice_id' => 'en_bat'],
            ]],
            [1, 'hindi', 'easy', 'सही फल को उसकी हिन्दी मात्रा/शब्द से मिलाएँ।', 'सही फल को उसके हिन्दी नाम से मिलाएँ।', 'interactive_matching', [
                'schema_version' => 1, 'interaction_type' => 'interactive_matching', 'renderer_version' => 1,
                'left_items' => [
                    ['id' => 'hi_apple', 'label_en' => 'Apple 🍎', 'label_hi' => '🍎 फल 1', 'asset_key' => 'red_apple'],
                    ['id' => 'hi_mango', 'label_en' => 'Mango 🥭', 'label_hi' => '🥭 फल 2', 'asset_key' => 'mango'],
                ],
                'right_items' => [
                    ['id' => 'hi_aam', 'label_en' => 'Aam (आम)', 'label_hi' => 'आम'],
                    ['id' => 'hi_seb', 'label_en' => 'Seb (सेब)', 'label_hi' => 'सेब'],
                ],
                'answer' => ['type' => 'pairs', 'pairs' => ['hi_apple' => 'hi_seb', 'hi_mango' => 'hi_aam']],
            ]],
        ];

        foreach ($interactiveList as $iq) {
            [$grade, $subj, $diff, $qEn, $qHi, $typeSlug, $config] = $iq;
            $questionService->create([
                'class_id' => $classes[$grade]->id,
                'subject_id' => $subjects[$subj]->id,
                'topic_id' => $topicFor($grade, $subj),
                'question_type' => Question::TYPE_INTERACTIVE,
                'difficulty' => $diff,
                'points' => 20,
                'translations' => [
                    'en' => ['question_text' => $qEn],
                    'hi' => ['question_text' => $qHi],
                ],
                'interaction' => [
                    'interaction_type' => $typeSlug,
                    'config_json' => $config,
                ],
            ], $author);
        }
    }
}
