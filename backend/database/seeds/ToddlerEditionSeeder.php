<?php

use App\Models\Activity;
use App\Models\ActivityAnswer;
use App\Models\ActivityAsset;
use App\Models\ActivityConfiguration;
use App\Models\ActivityTemplate;
use App\Models\ActivityTranslation;
use App\Models\ActivityType;
use App\Models\ActivityVersion;
use App\Models\AppRelease;
use App\Models\Character;
use App\Models\LearningWorld;
use App\Models\ReleaseActivity;
use App\Models\SchoolClass;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

class ToddlerEditionSeeder extends Seeder
{
    public function run()
    {
        $admin = User::where('email', 'admin@kidslearning.local')->first() ?: User::first();
        $milo = Character::where('slug', 'milo')->first();

        // 1. Seed 6 Toddler Learning Worlds
        $worldsData = [
            [
                'slug' => 'color-world',
                'name_en' => 'Color World',
                'name_hi' => 'रंगों की दुनिया',
                'description_en' => 'Match, sort, find, and color playful drawings!',
                'description_hi' => 'रंग मिलाएँ, छाँटें और सुंदर चित्रों में रंग भरें!',
                'icon_key' => 'palette',
                'color_hex' => '#F472B6',
                'sort_order' => 1,
            ],
            [
                'slug' => 'number-world',
                'name_en' => 'Number World',
                'name_hi' => 'गिनती की दुनिया',
                'description_en' => 'Count apples, drag bananas, and learn 1–10!',
                'description_hi' => 'सेब गिनें, केले टोकरी में रखें और 1–10 सीखें!',
                'icon_key' => 'numbers',
                'color_hex' => '#38BDF8',
                'sort_order' => 2,
            ],
            [
                'slug' => 'shape-world',
                'name_en' => 'Shape World',
                'name_hi' => 'आकारों की दुनिया',
                'description_en' => 'Circles, stars, hearts, and shape puzzles!',
                'description_hi' => 'गोला, तारा, दिल और आकार पहेलियाँ!',
                'icon_key' => 'shapes',
                'color_hex' => '#A78BFA',
                'sort_order' => 3,
            ],
            [
                'slug' => 'animal-world',
                'name_en' => 'Animal World',
                'name_hi' => 'जानवरों की दुनिया',
                'description_en' => 'Listen to animal sounds, match shadows & babies!',
                'description_hi' => 'जानवरों की आवाज़ सुनें, परछाई और बच्चे मिलाएँ!',
                'icon_key' => 'pets',
                'color_hex' => '#34D399',
                'sort_order' => 4,
            ],
            [
                'slug' => 'my-world',
                'name_en' => 'My World',
                'name_hi' => 'मेरी दुनिया',
                'description_en' => 'Explore fruits, veggies, body parts, objects & vehicles!',
                'description_hi' => 'फल, सब्ज़ियाँ, शरीर के अंग, वस्तुएँ और वाहन पहचानें!',
                'icon_key' => 'sunny',
                'color_hex' => '#FBBF24',
                'sort_order' => 5,
            ],
            [
                'slug' => 'puzzle-world',
                'name_en' => 'Puzzle World',
                'name_hi' => 'पहेली की दुनिया',
                'description_en' => 'Memory cards, tracing lines, patterns & puzzles!',
                'description_hi' => 'मेमोरी कार्ड, रेखा ट्रेसिंग, पैटर्न और पहेलियाँ!',
                'icon_key' => 'extension',
                'color_hex' => '#FB923C',
                'sort_order' => 6,
            ],
        ];

        $worlds = [];
        foreach ($worldsData as $w) {
            $worlds[$w['slug']] = LearningWorld::updateOrCreate(['slug' => $w['slug']], $w + ['is_active' => true]);
        }

        // 2. Seed 20 Activity Types
        $typesData = [
            ['color_matching', 'Color Matching', 'रंग मिलान'],
            ['color_filling', 'Color Filling', 'चित्र में रंग भरें'],
            ['color_sorting', 'Color Sorting', 'रंग छाँटें'],
            ['find_color', 'Find the Color', 'सही रंग ढूँढें'],
            ['object_counting', 'Object Counting', 'वस्तुएँ गिनें'],
            ['number_matching', 'Number Matching', 'अंक मिलान'],
            ['count_and_drag', 'Count & Drag', 'गिनकर टोकरी में रखें'],
            ['number_sequence', 'Number Sequence', 'संख्या क्रम'],
            ['shape_matching', 'Shape Matching', 'आकार मिलान'],
            ['shape_sorting', 'Shape Sorting', 'आकार छाँटें'],
            ['animal_recognition', 'Animal Recognition', 'जानवर पहचानें'],
            ['animal_sound', 'Animal Sound', 'जानवर की आवाज़'],
            ['shadow_matching', 'Shadow Matching', 'परछाई मिलान'],
            ['parent_baby_matching', 'Parent & Baby Matching', 'माँ और बच्चा मिलान'],
            ['picture_puzzle', 'Picture Puzzle', 'चित्र पहेली'],
            ['memory_matching', 'Memory Matching', 'मेमोरी कार्ड'],
            ['drag_and_drop', 'Drag & Drop', 'खींचें और छोड़ें'],
            ['tracing', 'Trace Lines & Shapes', 'रेखा और आकार ट्रेस करें'],
            ['object_exploration', 'Explore Objects', 'वस्तु खोजें'],
            ['pattern_completion', 'Pattern Completion', 'पैटर्न पूरा करें'],
        ];

        $types = [];
        foreach ($typesData as $t) {
            $types[$t[0]] = ActivityType::updateOrCreate(
                ['slug' => $t[0]],
                [
                    'name_en' => $t[1],
                    'name_hi' => $t[2],
                    'description' => $t[1] . ' toddler interactive activity renderer',
                    'current_schema_version' => 1,
                    'min_renderer_version' => 1,
                    'json_schema' => ['type' => 'object', 'required' => ['schema_version', 'activity_type']],
                    'is_active' => true,
                ]
            );
        }

        // 3. Seed Vector SVG Coloring Assets with addressable region IDs
        $coloringAssets = [
            [
                'asset_key' => 'svg_butterfly',
                'name_en' => 'Butterfly Coloring Drawing',
                'name_hi' => 'तितली रंग भरने का चित्र',
                'svg_content' => '<svg viewBox="0 0 240 200" xmlns="http://www.w3.org/2000/svg"><path id="left_upper_wing" d="M115 95 C75 20,15 35,30 95 C40 120,85 110,115 100 Z" /><path id="right_upper_wing" d="M125 95 C165 20,225 35,210 95 C200 120,155 110,125 100 Z" /><path id="left_lower_wing" d="M115 108 C75 115,35 145,55 175 C80 185,105 155,115 120 Z" /><path id="right_lower_wing" d="M125 108 C165 115,205 145,185 175 C160 185,135 155,125 120 Z" /><ellipse id="body" cx="120" cy="110" rx="10" ry="52" /><circle id="head" cx="120" cy="52" r="14" /></svg>',
                'metadata' => ['regions' => ['left_upper_wing', 'right_upper_wing', 'left_lower_wing', 'right_lower_wing', 'body', 'head']],
            ],
            [
                'asset_key' => 'svg_flower',
                'name_en' => 'Happy Flower Drawing',
                'name_hi' => 'प्यारा फूल चित्र',
                'svg_content' => '<svg viewBox="0 0 220 220" xmlns="http://www.w3.org/2000/svg"><circle id="petal_top" cx="110" cy="50" r="30" /><circle id="petal_right" cx="165" cy="95" r="30" /><circle id="petal_bottom" cx="110" cy="140" r="30" /><circle id="petal_left" cx="55" cy="95" r="30" /><circle id="center" cx="110" cy="95" r="28" /><rect id="stem" x="104" y="155" width="12" height="55" rx="6" /></svg>',
                'metadata' => ['regions' => ['petal_top', 'petal_right', 'petal_bottom', 'petal_left', 'center', 'stem']],
            ],
            [
                'asset_key' => 'svg_fish',
                'name_en' => 'Cute Fish Drawing',
                'name_hi' => 'प्यारी मछली चित्र',
                'svg_content' => '<svg viewBox="0 0 240 180" xmlns="http://www.w3.org/2000/svg"><ellipse id="fish_body" cx="115" cy="95" rx="65" ry="44" /><polygon id="fish_tail" points="175,95 225,55 225,135" /><polygon id="top_fin" points="95,52 125,20 140,54" /><polygon id="bottom_fin" points="100,136 125,162 140,135" /></svg>',
                'metadata' => ['regions' => ['fish_body', 'fish_tail', 'top_fin', 'bottom_fin']],
            ],
            [
                'asset_key' => 'svg_rocket',
                'name_en' => 'Space Rocket Drawing',
                'name_hi' => 'रॉकेट चित्र',
                'svg_content' => '<svg viewBox="0 0 220 220" xmlns="http://www.w3.org/2000/svg"><polygon id="nose_cone" points="110,20 75,75 145,75" /><rect id="rocket_body" x="75" y="75" width="70" height="90" rx="10" /><circle id="window" cx="110" cy="115" r="20" /><polygon id="left_fin" points="75,130 45,170 75,165" /><polygon id="right_fin" points="145,130 175,170 145,165" /></svg>',
                'metadata' => ['regions' => ['nose_cone', 'rocket_body', 'window', 'left_fin', 'right_fin']],
            ],
            [
                'asset_key' => 'svg_iron_hero',
                'name_en' => 'Iron Hero Suit',
                'name_hi' => 'आयरन हीरो सूट',
                'svg_content' => '<svg viewBox="0 0 220 240" xmlns="http://www.w3.org/2000/svg"><rect id="helmet" x="76" y="18" width="68" height="62" rx="22" /><rect id="chest_armor" x="62" y="88" width="96" height="72" rx="16" /><circle id="arc_core" cx="110" cy="122" r="16" /></svg>',
                'metadata' => ['regions' => ['helmet', 'faceplate', 'chest_armor', 'arc_core', 'left_arm', 'right_arm', 'legs']],
            ],
            [
                'asset_key' => 'svg_super_kid',
                'name_en' => 'Super Cape Hero',
                'name_hi' => 'सुपर हीरो चित्र',
                'svg_content' => '<svg viewBox="0 0 220 240" xmlns="http://www.w3.org/2000/svg"><polygon id="cape" points="65,92 155,92 182,195 38,195" /><rect id="torso" x="74" y="92" width="72" height="72" rx="14" /></svg>',
                'metadata' => ['regions' => ['cape', 'head', 'mask', 'torso', 'chest_star', 'boots']],
            ],
            [
                'asset_key' => 'svg_robot_buddy',
                'name_en' => 'Cartoon Robot Buddy',
                'name_hi' => 'कार्टून रोबोट चित्र',
                'svg_content' => '<svg viewBox="0 0 220 240" xmlns="http://www.w3.org/2000/svg"><rect id="head" x="68" y="36" width="84" height="58" rx="16" /><rect id="body" x="58" y="104" width="104" height="76" rx="16" /></svg>',
                'metadata' => ['regions' => ['antenna_ball', 'head', 'visor', 'body', 'tummy_panel', 'left_arm', 'right_arm', 'feet']],
            ],
            [
                'asset_key' => 'svg_dino_buddy',
                'name_en' => 'Happy Cartoon Dino',
                'name_hi' => 'प्यारा डायनासोर चित्र',
                'svg_content' => '<svg viewBox="0 0 240 220" xmlns="http://www.w3.org/2000/svg"><ellipse id="body" cx="120" cy="135" rx="58" ry="44" /><circle id="head" cx="158" cy="70" r="34" /></svg>',
                'metadata' => ['regions' => ['tail', 'spikes', 'body', 'belly', 'head', 'legs']],
            ],
            [
                'asset_key' => 'svg_unicorn',
                'name_en' => 'Magic Unicorn',
                'name_hi' => 'जादुई यूनिकॉर्न',
                'svg_content' => '<svg viewBox="0 0 240 220" xmlns="http://www.w3.org/2000/svg"><ellipse id="body" cx="115" cy="145" rx="55" ry="36" /><circle id="head" cx="162" cy="82" r="28" /></svg>',
                'metadata' => ['regions' => ['horn', 'mane', 'wing', 'head', 'body', 'tail']],
            ],
            [
                'asset_key' => 'svg_castle',
                'name_en' => 'Storybook Castle',
                'name_hi' => 'कार्टून महल',
                'svg_content' => '<svg viewBox="0 0 240 220" xmlns="http://www.w3.org/2000/svg"><rect id="main_wall" x="65" y="95" width="110" height="95" /><polygon id="left_roof" points="35,75 55,35 75,75" /></svg>',
                'metadata' => ['regions' => ['left_roof', 'right_roof', 'left_tower', 'right_tower', 'main_wall', 'arch_door', 'flag']],
            ],
        ];

        foreach ($coloringAssets as $asset) {
            ActivityAsset::updateOrCreate(
                ['asset_key' => $asset['asset_key']],
                [
                    'asset_type' => 'svg',
                    'name_en' => $asset['name_en'],
                    'name_hi' => $asset['name_hi'],
                    'svg_content' => $asset['svg_content'],
                    'checksum_sha256' => hash('sha256', $asset['svg_content']),
                    'asset_version' => 1,
                    'metadata' => $asset['metadata'],
                ]
            );
        }

        // 4. Reusable Activity Templates
        $templates = [
            ['tpl_color_match', 'color_matching', 'Color Match Objects', 'रंग और वस्तु मिलान', '2-3', ['schema_version' => 1, 'activity_type' => 'color_matching', 'palette_mode' => 'basic']],
            ['tpl_butterfly_fill', 'color_filling', 'Vector Coloring Template', 'चित्र में रंग भरने का टेम्पलेट', '2-3', ['schema_version' => 1, 'activity_type' => 'color_filling', 'template_key' => 'butterfly']],
            ['tpl_apple_count', 'object_counting', 'Tap & Count Objects', 'टैप करके गिनती', '3-4', ['schema_version' => 1, 'activity_type' => 'object_counting', 'object_emoji' => '🍎', 'target_count' => 5]],
            ['tpl_shape_match', 'shape_matching', 'Shape Outline Drag', 'आकार और खाँचा मिलान', '3-4', ['schema_version' => 1, 'activity_type' => 'shape_matching']],
            ['tpl_animal_sound', 'animal_sound', 'Animal Sound Guess', 'जानवर की आवाज़ पहचानो', '2-3', ['schema_version' => 1, 'activity_type' => 'animal_sound']],
            ['tpl_memory_cards', 'memory_matching', 'Flip Memory Cards', 'मेमोरी कार्ड खेल', '4-5', ['schema_version' => 1, 'activity_type' => 'memory_matching']],
            ['tpl_tracing_shape', 'tracing', 'Finger Trace Shape', 'उँगली से आकार ट्रेस करें', '4-5', ['schema_version' => 1, 'activity_type' => 'tracing']],
        ];
        foreach ($templates as $tpl) {
            ActivityTemplate::updateOrCreate(
                ['slug' => $tpl[0]],
                [
                    'activity_type_id' => $types[$tpl[1]]->id,
                    'name_en' => $tpl[2],
                    'name_hi' => $tpl[3],
                    'age_group' => $tpl[4],
                    'schema_version' => 1,
                    'default_config' => $tpl[5],
                    'is_active' => true,
                ]
            );
        }

        // 5. Seed Sample Bilingual Activities (idempotent by sticker_key so new packs add cleanly)
        $existingStickers = Activity::whereNotNull('sticker_key')->pluck('sticker_key')->all();
        $samples = [
            // ================= COLOR WORLD (including Cartoon Heroes & Drawings!) =================
            [
                'world' => 'color-world', 'type' => 'color_filling', 'age' => '2-3', 'diff' => 'easy', 'sticker' => 'sticker_iron_hero',
                'en' => ['Color the Iron Hero', 'Paint the Iron Hero helmet, suit, and glowing chest core!', 'Try crimson red and bright gold colors!', 'Awesome! Your Iron Hero suit shines bright!'],
                'hi' => ['आयरन हीरो में रंग भरें', 'आयरन हीरो के हेलमेट, सूट और चमकते कोर में रंग भरें!', 'लाल और सुनहरा रंग आज़माएँ!', 'वाह! आपका आयरन हीरो सूट चमक उठा!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'color_filling',
                    'template_key' => 'iron_hero', 'min_regions_to_complete' => 4,
                    'palette' => ['#DC2626', '#FACC15', '#38BDF8', '#22C55E', '#FB923C', '#8B5CF6'],
                ],
                'answer' => ['type' => 'coloring', 'min_regions' => 4],
            ],
            [
                'world' => 'color-world', 'type' => 'color_filling', 'age' => '2-3', 'diff' => 'easy', 'sticker' => 'sticker_super_kid',
                'en' => ['Color the Super Hero', 'Pick bright hero colors for the flying cape, mask, and star!', 'Tap the star emblem and cape!', 'Woohoo! What a super colorful hero!'],
                'hi' => ['सुपर हीरो में रंग भरें', 'सुपर हीरो की केप, मास्क और तारे में मनपसंद रंग भरें!', 'बीच के तारे और केप पर टैप करें!', 'वाह! कितना शानदार सुपर हीरो बना!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'color_filling',
                    'template_key' => 'super_kid', 'min_regions_to_complete' => 4,
                    'palette' => ['#3B82F6', '#EF4444', '#FACC15', '#22C55E', '#FB923C', '#EC4899'],
                ],
                'answer' => ['type' => 'coloring', 'min_regions' => 4],
            ],
            [
                'world' => 'color-world', 'type' => 'color_filling', 'age' => '3-4', 'diff' => 'easy', 'sticker' => 'sticker_robot_buddy',
                'en' => ['Color Cartoon Robot', 'Tap colors to paint the cute Cartoon Robot and visor!', 'Start with the robot head and glowing tummy panel.', 'Beep boop! Coolest colorful robot ever!'],
                'hi' => ['कार्टून रोबोट रंगें', 'प्यारे कार्टून रोबोट और स्क्रीन में सुंदर रंग भरें!', 'रोबोट के सिर और पेट के पैनल से शुरू करें।', 'बीप-बूप! बहुत सुंदर रोबोट बना!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'color_filling',
                    'template_key' => 'robot_buddy', 'min_regions_to_complete' => 4,
                    'palette' => ['#38BDF8', '#FACC15', '#EF4444', '#22C55E', '#A855F7', '#FB923C'],
                ],
                'answer' => ['type' => 'coloring', 'min_regions' => 4],
            ],
            [
                'world' => 'color-world', 'type' => 'color_filling', 'age' => '2-3', 'diff' => 'easy', 'sticker' => 'sticker_dino_buddy',
                'en' => ['Color Happy Dino', 'Give the baby dinosaur colorful spots, belly, and spikes!', 'Green, yellow, and orange look fun on Dino!', 'Roar! What a happy colorful dinosaur!'],
                'hi' => ['डायनासोर में रंग भरें', 'प्यारे डायनासोर की पीठ, पेट और पूँछ में रंग भरें!', 'हरा, पीला और नारंगी रंग चुनें!', 'शाबाश! बहुत प्यारा डायनासोर!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'color_filling',
                    'template_key' => 'dino_buddy', 'min_regions_to_complete' => 4,
                    'palette' => ['#22C55E', '#FACC15', '#FB923C', '#3B82F6', '#EC4899', '#8B5CF6'],
                ],
                'answer' => ['type' => 'coloring', 'min_regions' => 4],
            ],
            [
                'world' => 'color-world', 'type' => 'color_filling', 'age' => '3-4', 'diff' => 'easy', 'sticker' => 'sticker_unicorn_paint',
                'en' => ['Color Magic Unicorn', 'Paint the unicorn’s magical horn, mane, wings, and tail!', 'Try pink, purple, sky blue, and gold!', 'Sparkle magic! Your unicorn looks dreamy!'],
                'hi' => ['जादुई यूनिकॉर्न रंगें', 'यूनिकॉर्न के सींग, पंख और पूँछ में जादुई रंग भरें!', 'गुलाबी, बैंगनी और सुनहरे रंग चुनें!', 'वाह! जादुई यूनिकॉर्न बहुत सुंदर लगा!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'color_filling',
                    'template_key' => 'unicorn', 'min_regions_to_complete' => 4,
                    'palette' => ['#EC4899', '#A855F7', '#38BDF8', '#FACC15', '#22C55E', '#FB923C'],
                ],
                'answer' => ['type' => 'coloring', 'min_regions' => 4],
            ],
            [
                'world' => 'color-world', 'type' => 'color_filling', 'age' => '3-4', 'diff' => 'easy', 'sticker' => 'sticker_castle_paint',
                'en' => ['Color Cartoon Castle', 'Color the tall castle towers, roofs, flag, and big door!', 'Tap the pointy roofs and wide wooden gate!', 'Royal job! What a bright fairy castle!'],
                'hi' => ['कार्टून महल में रंग भरें', 'महल के ऊँचे बुर्ज, छत, झंडा और दरवाज़ा रंगें!', 'छतों और बड़े दरवाज़े पर रंग भरें।', 'वाह! कितना सुंदर महल बनाया!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'color_filling',
                    'template_key' => 'castle', 'min_regions_to_complete' => 4,
                    'palette' => ['#A855F7', '#FACC15', '#EC4899', '#38BDF8', '#FB923C', '#22C55E'],
                ],
                'answer' => ['type' => 'coloring', 'min_regions' => 4],
            ],
            [
                'world' => 'color-world', 'type' => 'color_filling', 'age' => '2-3', 'diff' => 'easy', 'sticker' => 'sticker_fish_paint',
                'en' => ['Color the Ocean Fish', 'Paint the swimming fish body, fins, and tail!', 'Try bright orange, blue, and yellow!', 'Splash splash! What a happy fish!'],
                'hi' => ['समुद्री मछली रंगें', 'प्यारी मछली के शरीर, पंख और पूँछ में रंग भरें!', 'नारंगी, नीला और पीला रंग आज़माएँ!', 'वाह! बहुत प्यारी रंगीन मछली!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'color_filling',
                    'template_key' => 'fish', 'min_regions_to_complete' => 3,
                    'palette' => ['#FB923C', '#38BDF8', '#FACC15', '#EC4899', '#22C55E', '#8B5CF6'],
                ],
                'answer' => ['type' => 'coloring', 'min_regions' => 3],
            ],
            [
                'world' => 'color-world', 'type' => 'color_matching', 'age' => '2-3', 'diff' => 'easy', 'sticker' => 'sticker_rainbow_match',
                'en' => ['Color Matching', 'Drag each colorful object to its matching color box!', 'Look at the color of the apple and star.', 'Yay! Every color matches beautifully!'],
                'hi' => ['रंग मिलाएँ', 'हर रंगीन चीज़ को उसके जैसे रंग के डिब्बे में खींचें!', 'सेब और तारे के रंग को देखें।', 'वाह! सभी रंग बिल्कुल सही मिले!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'color_matching',
                    'items' => [
                        ['id' => 'apple', 'label_en' => 'Red Apple', 'label_hi' => 'लाल सेब', 'emoji' => '🍎', 'color_hex' => '#EF4444', 'color_key' => 'red'],
                        ['id' => 'ball', 'label_en' => 'Blue Ball', 'label_hi' => 'नीली गेंद', 'emoji' => '🔵', 'color_hex' => '#3B82F6', 'color_key' => 'blue'],
                        ['id' => 'star', 'label_en' => 'Yellow Star', 'label_hi' => 'पीला तारा', 'emoji' => '⭐', 'color_hex' => '#FACC15', 'color_key' => 'yellow'],
                        ['id' => 'leaf', 'label_en' => 'Green Leaf', 'label_hi' => 'हरी पत्ती', 'emoji' => '🍃', 'color_hex' => '#22C55E', 'color_key' => 'green'],
                    ],
                    'targets' => [
                        ['color_key' => 'red', 'label_en' => 'Red', 'label_hi' => 'लाल', 'color_hex' => '#EF4444'],
                        ['color_key' => 'blue', 'label_en' => 'Blue', 'label_hi' => 'नीला', 'color_hex' => '#3B82F6'],
                        ['color_key' => 'yellow', 'label_en' => 'Yellow', 'label_hi' => 'पीला', 'color_hex' => '#FACC15'],
                        ['color_key' => 'green', 'label_en' => 'Green', 'label_hi' => 'हरा', 'color_hex' => '#22C55E'],
                    ],
                ],
                'answer' => ['type' => 'color_pairs', 'pairs' => ['apple' => 'red', 'ball' => 'blue', 'star' => 'yellow', 'leaf' => 'green']],
            ],
            [
                'world' => 'color-world', 'type' => 'color_filling', 'age' => '2-3', 'diff' => 'easy', 'sticker' => 'sticker_butterfly_artist',
                'en' => ['Color the Butterfly', 'Pick a color below and tap the butterfly wings to paint!', 'Tap any wing or body part after picking a color.', 'Wow! What a beautiful colorful butterfly!'],
                'hi' => ['तितली में रंग भरें', 'नीचे से रंग चुनें और तितली के पंखों पर टैप करें!', 'कोई रंग चुनकर तितली के हिस्से पर दबाएँ।', 'वाह! कितनी सुंदर रंग-बिरंगी तितली!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'color_filling',
                    'template_key' => 'butterfly', 'min_regions_to_complete' => 4,
                    'palette' => ['#EF4444', '#3B82F6', '#FACC15', '#22C55E', '#FB923C', '#EC4899'],
                ],
                'answer' => ['type' => 'coloring', 'min_regions' => 4],
            ],
            [
                'world' => 'color-world', 'type' => 'color_filling', 'age' => '3-4', 'diff' => 'easy', 'sticker' => 'sticker_flower_artist',
                'en' => ['Paint the Flower', 'Color the flower petals with your favorite colors!', 'Tap each petal and the round flower center.', 'Your garden flower looks bright and happy!'],
                'hi' => ['फूल में रंग भरें', 'अपने मनपसंद रंगों से फूल की पंखुड़ियों को सजाएँ!', 'हर पंखुड़ी और बीच के गोले पर टैप करें।', 'आपका फूल बहुत खिल उठा!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'color_filling',
                    'template_key' => 'flower', 'min_regions_to_complete' => 4,
                    'palette' => ['#EC4899', '#FACC15', '#A855F7', '#22C55E', '#38BDF8', '#FB923C'],
                ],
                'answer' => ['type' => 'coloring', 'min_regions' => 4],
            ],
            [
                'world' => 'color-world', 'type' => 'color_sorting', 'age' => '3-4', 'diff' => 'medium', 'sticker' => 'sticker_red_basket',
                'en' => ['Sort into Color Baskets', 'Put each fruit into the matching Red or Yellow basket!', 'Strawberry is Red, Banana is Yellow.', 'Super sorting! Both baskets are full!'],
                'hi' => ['रंगों की टोकरी भरें', 'हर फल को उसकी लाल या पीली टोकरी में रखें!', 'स्ट्रॉबेरी लाल है, केला पीला है।', 'बहुत बढ़िया! दोनों टोकरियाँ सही भरीं!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'color_sorting',
                    'baskets' => [
                        ['id' => 'red', 'label_en' => 'Red Basket', 'label_hi' => 'लाल टोकरी', 'color_hex' => '#EF4444'],
                        ['id' => 'yellow', 'label_en' => 'Yellow Basket', 'label_hi' => 'पीली टोकरी', 'color_hex' => '#FACC15'],
                    ],
                    'items' => [
                        ['id' => 'apple', 'emoji' => '🍎', 'label_en' => 'Apple', 'label_hi' => 'सेब', 'basket_id' => 'red'],
                        ['id' => 'strawberry', 'emoji' => '🍓', 'label_en' => 'Strawberry', 'label_hi' => 'स्ट्रॉबेरी', 'basket_id' => 'red'],
                        ['id' => 'banana', 'emoji' => '🍌', 'label_en' => 'Banana', 'label_hi' => 'केला', 'basket_id' => 'yellow'],
                        ['id' => 'lemon', 'emoji' => '🍋', 'label_en' => 'Lemon', 'label_hi' => 'नींबू', 'basket_id' => 'yellow'],
                    ],
                ],
                'answer' => ['type' => 'baskets', 'mappings' => ['apple' => 'red', 'strawberry' => 'red', 'banana' => 'yellow', 'lemon' => 'yellow']],
            ],
            [
                'world' => 'color-world', 'type' => 'find_color', 'age' => '2-3', 'diff' => 'easy', 'sticker' => 'sticker_blue_whale',
                'en' => ['Find Something BLUE!', 'Milo asks: Can you tap the BLUE object?', 'Look for the color of the sky or ocean.', 'Awesome! That whale is bright blue!'],
                'hi' => ['नीली चीज़ ढूँढें!', 'माइलो पूछता है: नीले रंग की चीज़ पर टैप करें!', 'आसमान जैसा नीला रंग पहचानें।', 'शाबाश! नीली व्हेल बिल्कुल सही है!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'find_color',
                    'target_color' => 'blue', 'target_hex' => '#3B82F6',
                    'choices' => [
                        ['id' => 'whale', 'emoji' => '🐳', 'label_en' => 'Blue Whale', 'label_hi' => 'नीली व्हेल', 'color_key' => 'blue', 'color_hex' => '#3B82F6'],
                        ['id' => 'sun', 'emoji' => '☀️', 'label_en' => 'Yellow Sun', 'label_hi' => 'पीला सूरज', 'color_key' => 'yellow', 'color_hex' => '#FACC15'],
                        ['id' => 'frog', 'emoji' => '🐸', 'label_en' => 'Green Frog', 'label_hi' => 'हरा मेंढक', 'color_key' => 'green', 'color_hex' => '#22C55E'],
                    ],
                ],
                'answer' => ['type' => 'choice', 'correct_id' => 'whale'],
            ],
            [
                'world' => 'color-world', 'type' => 'pattern_completion', 'age' => '4-5', 'diff' => 'medium', 'sticker' => 'sticker_color_pattern',
                'en' => ['Complete the Color Pattern', 'Red, Blue, Red, Blue... Which color comes next?', 'The pattern takes turns between Red and Blue.', 'Clever! Red comes next in the pattern!'],
                'hi' => ['रंगों का पैटर्न पूरा करें', 'लाल, नीला, लाल, नीला... अब कौन सा रंग आएगा?', 'लाल और नीला बारी-बारी आ रहे हैं।', 'वाह! अगला रंग लाल है!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'pattern_completion',
                    'sequence' => [
                        ['label_en' => 'Red', 'label_hi' => 'लाल', 'emoji' => '🔴', 'color_hex' => '#EF4444'],
                        ['label_en' => 'Blue', 'label_hi' => 'नीला', 'emoji' => '🔵', 'color_hex' => '#3B82F6'],
                        ['label_en' => 'Red', 'label_hi' => 'लाल', 'emoji' => '🔴', 'color_hex' => '#EF4444'],
                        ['label_en' => 'Blue', 'label_hi' => 'नीला', 'emoji' => '🔵', 'color_hex' => '#3B82F6'],
                    ],
                    'options' => [
                        ['id' => 'red', 'label_en' => 'Red', 'label_hi' => 'लाल', 'emoji' => '🔴'],
                        ['id' => 'green', 'label_en' => 'Green', 'label_hi' => 'हरा', 'emoji' => '🟢'],
                    ],
                ],
                'answer' => ['type' => 'choice', 'correct_id' => 'red'],
            ],

            // ================= NUMBER WORLD (6) =================
            [
                'world' => 'number-world', 'type' => 'object_counting', 'age' => '2-3', 'diff' => 'easy', 'sticker' => 'sticker_5_apples',
                'en' => ['Count 5 Apples', 'Tap each apple to count 1 to 5, then tap number 5!', 'Tap every apple one by one.', 'Yay! You counted all 5 red apples!'],
                'hi' => ['5 सेब गिनें', 'हर सेब पर टैप करके गिनें और फिर संख्या 5 चुनें!', 'एक-एक करके हर सेब पर टैप करें।', 'बहुत बढ़िया! पूरे 5 लाल सेब!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'object_counting',
                    'object_emoji' => '🍎', 'target_count' => 5, 'choices' => [3, 5, 7],
                ],
                'answer' => ['type' => 'number', 'correct_value' => 5],
            ],
            [
                'world' => 'number-world', 'type' => 'number_matching', 'age' => '3-4', 'diff' => 'easy', 'sticker' => 'sticker_num_stars',
                'en' => ['Match Number & Stars', 'Match number 3 with three shining stars!', 'Count the stars inside each card first.', 'Super! 3 matches 3 stars!'],
                'hi' => ['अंक और तारे मिलाएँ', 'अंक 3 को तीन तारों से मिलाएँ!', 'हर कार्ड में तारे गिनकर जोड़ें।', 'शाबाश! 3 का सही जोड़ा तीन तारे!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'number_matching',
                    'left' => [
                        ['id' => 'n1', 'label_en' => '1', 'label_hi' => '1'],
                        ['id' => 'n2', 'label_en' => '2', 'label_hi' => '2'],
                        ['id' => 'n3', 'label_en' => '3', 'label_hi' => '3'],
                    ],
                    'right' => [
                        ['id' => 's3', 'label_en' => '⭐⭐⭐', 'label_hi' => '⭐⭐⭐', 'count' => 3],
                        ['id' => 's1', 'label_en' => '⭐', 'label_hi' => '⭐', 'count' => 1],
                        ['id' => 's2', 'label_en' => '⭐⭐', 'label_hi' => '⭐⭐', 'count' => 2],
                    ],
                ],
                'answer' => ['type' => 'pairs', 'pairs' => ['n1' => 's1', 'n2' => 's2', 'n3' => 's3']],
            ],
            [
                'world' => 'number-world', 'type' => 'count_and_drag', 'age' => '3-4', 'diff' => 'easy', 'sticker' => 'sticker_banana_basket',
                'en' => ['Drag 4 Bananas!', 'Drag 4 sweet bananas into Milo’s picnic basket!', 'Count carefully as you drop each banana inside.', 'Yum! 4 bananas in the basket!'],
                'hi' => ['टोकरी में 4 केले रखें!', 'माइलो की टोकरी में 4 मीठे केले खींचकर रखें!', 'गिनते हुए टोकरी में 4 केले डालें।', 'वाह! टोकरी में पूरे 4 केले!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'count_and_drag',
                    'object_emoji' => '🍌', 'total_available' => 6, 'target_count' => 4,
                    'basket_label_en' => 'Picnic Basket', 'basket_label_hi' => 'पिकनिक टोकरी',
                ],
                'answer' => ['type' => 'count', 'target_count' => 4],
            ],
            [
                'world' => 'number-world', 'type' => 'object_counting', 'age' => '2-3', 'diff' => 'easy', 'sticker' => 'sticker_3_ducks',
                'en' => ['Count 3 Little Ducks', 'Tap the 3 yellow ducks and pick number 3!', 'One, two, three!', 'Quack quack! You found 3 ducks!'],
                'hi' => ['3 बत्तख गिनें', '3 पीली बत्तखों पर टैप करें और 3 चुनें!', 'एक, दो, तीन!', 'क्वैक-क्वैक! पूरे 3 बत्तख!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'object_counting',
                    'object_emoji' => '🦆', 'target_count' => 3, 'choices' => [2, 3, 4],
                ],
                'answer' => ['type' => 'number', 'correct_value' => 3],
            ],
            [
                'world' => 'number-world', 'type' => 'find_color', 'age' => '3-4', 'diff' => 'easy', 'sticker' => 'sticker_find_5',
                'en' => ['Find Number 5', 'Look at the big numbers and tap number 5!', 'Look for the curved belly of 5.', 'Great eyes! That is number 5!'],
                'hi' => ['अंक 5 ढूँढें', 'बड़े अंकों में से 5 को पहचानकर टैप करें!', 'अंक 5 को ध्यान से देखें।', 'बहुत अच्छे! यही अंक 5 है!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'find_color',
                    'target_color' => 'five', 'target_hex' => '#0EA5E9',
                    'choices' => [
                        ['id' => 'n2', 'emoji' => '2️⃣', 'label_en' => '2', 'label_hi' => '2', 'color_key' => 'two', 'color_hex' => '#38BDF8'],
                        ['id' => 'n5', 'emoji' => '5️⃣', 'label_en' => '5', 'label_hi' => '5', 'color_key' => 'five', 'color_hex' => '#10B981'],
                        ['id' => 'n8', 'emoji' => '8️⃣', 'label_en' => '8', 'label_hi' => '8', 'color_key' => 'eight', 'color_hex' => '#A855F7'],
                    ],
                ],
                'answer' => ['type' => 'choice', 'correct_id' => 'n5'],
            ],
            [
                'world' => 'number-world', 'type' => 'number_sequence', 'age' => '4-5', 'diff' => 'medium', 'sticker' => 'sticker_train_1234',
                'en' => ['Complete the Number Train', '1, 2, ?, 4 — Which number goes in the empty spot?', 'What comes right after 2?', 'Choo-choo! 3 completes the train!'],
                'hi' => ['संख्या ट्रेन पूरी करें', '1, 2, ?, 4 — खाली जगह में कौन सा अंक आएगा?', '2 के ठीक बाद कौन सी संख्या आती है?', 'छुक-छुक! 3 से ट्रेन पूरी हो गई!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'number_sequence',
                    'sequence' => ['1', '2', '?', '4'],
                    'options' => [2, 3, 5, 6],
                ],
                'answer' => ['type' => 'number', 'correct_value' => 3],
            ],

            // ================= SHAPE WORLD (5) =================
            [
                'world' => 'shape-world', 'type' => 'shape_matching', 'age' => '2-3', 'diff' => 'easy', 'sticker' => 'sticker_shape_hero',
                'en' => ['Match the Shapes!', 'Drag Circle, Square, Triangle, and Star into their outlines!', 'Match the corners and curves.', 'Wonderful! All shapes fit right in!'],
                'hi' => ['आकार मिलाएँ!', 'गोला, वर्ग, त्रिभुज और तारा को उनके सही खाँचे में रखें!', 'हर आकार के कोने और घुमाव देखें।', 'वाह! सभी आकार बिल्कुल सही बैठे!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'shape_matching',
                    'shapes' => ['circle', 'square', 'triangle', 'star'],
                ],
                'answer' => ['type' => 'shapes', 'correct' => ['circle', 'square', 'triangle', 'star']],
            ],
            [
                'world' => 'shape-world', 'type' => 'shape_matching', 'age' => '3-4', 'diff' => 'medium', 'sticker' => 'sticker_heart_oval',
                'en' => ['Heart, Oval & Rectangle', 'Fit Heart, Oval, Rectangle, and Circle into the board!', 'An oval looks like a stretched circle.', 'Awesome! You know all these shapes!'],
                'hi' => ['दिल, अंडाकार और आयत', 'दिल, अंडाकार, आयत और गोले को सही जगह रखें!', 'अंडाकार थोड़ा लंबा गोला होता है।', 'शाबाश! आपने सभी आकार पहचान लिए!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'shape_matching',
                    'shapes' => ['heart', 'oval', 'rectangle', 'circle'],
                ],
                'answer' => ['type' => 'shapes', 'correct' => ['heart', 'oval', 'rectangle', 'circle']],
            ],
            [
                'world' => 'shape-world', 'type' => 'shape_sorting', 'age' => '3-4', 'diff' => 'medium', 'sticker' => 'sticker_pizza_clock',
                'en' => ['Match Shapes with Real Objects', 'Sort each object into Circle or Triangle!', 'A clock is round like a Circle, pizza slice has 3 sides!', 'Amazing real-world shape sorting!'],
                'hi' => ['वस्तुओं के आकार पहचानें', 'हर वस्तु को गोला या त्रिभुज डिब्बे में रखें!', 'घड़ी गोल है और पिज़्ज़ा का टुकड़ा तिकोना!', 'बहुत बढ़िया आकार मिलान!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'shape_sorting',
                    'buckets' => [
                        ['id' => 'circle', 'label_en' => 'Circle ⭕', 'label_hi' => 'गोला ⭕'],
                        ['id' => 'triangle', 'label_en' => 'Triangle 🔺', 'label_hi' => 'त्रिभुज 🔺'],
                    ],
                    'items' => [
                        ['id' => 'clock', 'emoji' => '🕒', 'label_en' => 'Clock', 'label_hi' => 'घड़ी', 'bucket_id' => 'circle'],
                        ['id' => 'cookie', 'emoji' => '🍪', 'label_en' => 'Cookie', 'label_hi' => 'बिस्कुट', 'bucket_id' => 'circle'],
                        ['id' => 'pizza', 'emoji' => '🍕', 'label_en' => 'Pizza Slice', 'label_hi' => 'पिज़्ज़ा', 'bucket_id' => 'triangle'],
                        ['id' => 'mountain', 'emoji' => '⛰️', 'label_en' => 'Mountain', 'label_hi' => 'पहाड़', 'bucket_id' => 'triangle'],
                    ],
                ],
                'answer' => ['type' => 'buckets', 'mappings' => ['clock' => 'circle', 'cookie' => 'circle', 'pizza' => 'triangle', 'mountain' => 'triangle']],
            ],
            [
                'world' => 'shape-world', 'type' => 'find_color', 'age' => '2-3', 'diff' => 'easy', 'sticker' => 'sticker_find_star',
                'en' => ['Find the Star Shape', 'Tap the shining STAR shape!', 'A star has 5 points.', 'Twinkle twinkle! That is the Star!'],
                'hi' => ['तारा आकार ढूँढें', 'चमकते तारे पर टैप करें!', 'तारे के 5 कोने होते हैं।', 'वाह! यही सुंदर तारा है!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'find_color',
                    'target_color' => 'star', 'target_hex' => '#FACC15',
                    'choices' => [
                        ['id' => 'circle', 'emoji' => '🔵', 'label_en' => 'Circle', 'label_hi' => 'गोला', 'color_key' => 'circle', 'color_hex' => '#3B82F6'],
                        ['id' => 'star', 'emoji' => '⭐', 'label_en' => 'Star', 'label_hi' => 'तारा', 'color_key' => 'star', 'color_hex' => '#FACC15'],
                        ['id' => 'square', 'emoji' => '🟩', 'label_en' => 'Square', 'label_hi' => 'वर्ग', 'color_key' => 'square', 'color_hex' => '#22C55E'],
                    ],
                ],
                'answer' => ['type' => 'choice', 'correct_id' => 'star'],
            ],
            [
                'world' => 'shape-world', 'type' => 'pattern_completion', 'age' => '4-5', 'diff' => 'medium', 'sticker' => 'sticker_shape_pattern',
                'en' => ['Find the Missing Shape', 'Circle, Triangle, Circle, ? — Which shape fits next?', 'Circle and Triangle repeat one after another.', 'Super smart! Triangle is next!'],
                'hi' => ['गायब आकार पहचानें', 'गोला, त्रिभुज, गोला, ? — आगे कौन सा आकार आएगा?', 'गोला और त्रिभुज बारी-बारी आते हैं।', 'बिल्कुल सही! अगला त्रिभुज है!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'pattern_completion',
                    'sequence' => [
                        ['label_en' => 'Circle', 'label_hi' => 'गोला', 'emoji' => '🔵'],
                        ['label_en' => 'Triangle', 'label_hi' => 'त्रिभुज', 'emoji' => '🔺'],
                        ['label_en' => 'Circle', 'label_hi' => 'गोला', 'emoji' => '🔵'],
                    ],
                    'options' => [
                        ['id' => 'triangle', 'label_en' => 'Triangle', 'label_hi' => 'त्रिभुज', 'emoji' => '🔺'],
                        ['id' => 'square', 'label_en' => 'Square', 'label_hi' => 'वर्ग', 'emoji' => '🟦'],
                    ],
                ],
                'answer' => ['type' => 'choice', 'correct_id' => 'triangle'],
            ],

            // ================= ANIMAL WORLD (5) =================
            [
                'world' => 'animal-world', 'type' => 'animal_sound', 'age' => '2-3', 'diff' => 'easy', 'sticker' => 'sticker_moo_cow',
                'en' => ['Who Says MOO?', 'Listen to the sound and tap who makes it!', 'Tap Play Sound to hear "Moooo!"', 'Yes! The friendly Cow says Moo!'],
                'hi' => ['रँभाने की आवाज़ किसकी है?', 'आवाज़ सुनें और सही जानवर पर टैप करें!', 'आवाज़ सुनने के लिए बटन दबाएँ।', 'बहुत बढ़िया! गाय माँ कहती है!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'animal_sound',
                    'sound_key' => 'cow', 'sound_phrase_en' => 'Moooo! Moooo!', 'sound_phrase_hi' => 'माँ! माँ!',
                    'animals' => [
                        ['id' => 'cow', 'emoji' => '🐄', 'name_en' => 'Cow', 'name_hi' => 'गाय'],
                        ['id' => 'cat', 'emoji' => '🐱', 'name_en' => 'Cat', 'name_hi' => 'बिल्ली'],
                        ['id' => 'dog', 'emoji' => '🐶', 'name_en' => 'Dog', 'name_hi' => 'कुत्ता'],
                    ],
                ],
                'answer' => ['type' => 'animal', 'correct_id' => 'cow'],
            ],
            [
                'world' => 'animal-world', 'type' => 'animal_sound', 'age' => '2-3', 'diff' => 'easy', 'sticker' => 'sticker_roar_lion',
                'en' => ['Who Goes ROAR?', 'Listen closely! Who is the king with the loud Roar?', 'Tap Listen Again if you want to hear the Roar!', 'Roar! Yes, that is the Lion!'],
                'hi' => ['दहाड़ किसकी है?', 'ध्यान से सुनें! ज़ोर से कौन दहाड़ता है?', 'दोबारा सुनने के लिए स्पीकर दबाएँ।', 'दहाड़! बिल्कुल सही, वह शेर है!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'animal_sound',
                    'sound_key' => 'lion', 'sound_phrase_en' => 'Roaaaar!', 'sound_phrase_hi' => 'गर्जना! शेर की दहाड़!',
                    'animals' => [
                        ['id' => 'rabbit', 'emoji' => '🐰', 'name_en' => 'Rabbit', 'name_hi' => 'खरगोश'],
                        ['id' => 'lion', 'emoji' => '🦁', 'name_en' => 'Lion', 'name_hi' => 'शेर'],
                        ['id' => 'fish', 'emoji' => '🐟', 'name_en' => 'Fish', 'name_hi' => 'मछली'],
                    ],
                ],
                'answer' => ['type' => 'animal', 'correct_id' => 'lion'],
            ],
            [
                'world' => 'animal-world', 'type' => 'animal_recognition', 'age' => '2-3', 'diff' => 'easy', 'sticker' => 'sticker_elephant',
                'en' => ['Meet the Elephant!', 'Can you find the big Elephant with a long trunk?', 'Look for big ears and a long trunk!', 'Trumpet! Yes, that is Elephant!'],
                'hi' => ['हाथी को पहचानें!', 'लंबी सूँड़ वाले बड़े हाथी पर टैप करें!', 'बड़े कान और लंबी सूँड़ देखें।', 'शाबाश! यही हाथी है!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'animal_recognition',
                    'target_id' => 'elephant',
                    'animals' => [
                        ['id' => 'elephant', 'emoji' => '🐘', 'name_en' => 'Elephant', 'name_hi' => 'हाथी'],
                        ['id' => 'monkey', 'emoji' => '🐵', 'name_en' => 'Monkey', 'name_hi' => 'बंदर'],
                        ['id' => 'horse', 'emoji' => '🐴', 'name_en' => 'Horse', 'name_hi' => 'घोड़ा'],
                        ['id' => 'bird', 'emoji' => '🐦', 'name_en' => 'Bird', 'name_hi' => 'चिड़िया'],
                    ],
                ],
                'answer' => ['type' => 'animal', 'correct_id' => 'elephant'],
            ],
            [
                'world' => 'animal-world', 'type' => 'shadow_matching', 'age' => '3-4', 'diff' => 'medium', 'sticker' => 'sticker_shadows',
                'en' => ['Match Animal Shadows', 'Match the Cat, Rabbit, and Monkey with their dark shadows!', 'Look closely at the ears and tail!', 'Awesome shadow detective!'],
                'hi' => ['जानवर की परछाई मिलाएँ', 'बिल्ली, खरगोश और बंदर को उनकी परछाई से मिलाएँ!', 'कानों और पूँछ के आकार को देखें।', 'वाह! आपने सभी परछाइयाँ ढूँढ लीं!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'shadow_matching',
                    'animals' => [
                        ['id' => 'cat', 'emoji' => '🐱', 'name_en' => 'Cat', 'name_hi' => 'बिल्ली'],
                        ['id' => 'rabbit', 'emoji' => '🐰', 'name_en' => 'Rabbit', 'name_hi' => 'खरगोश'],
                        ['id' => 'monkey', 'emoji' => '🐵', 'name_en' => 'Monkey', 'name_hi' => 'बंदर'],
                    ],
                ],
                'answer' => ['type' => 'shadows', 'pairs' => ['cat' => 'cat', 'rabbit' => 'rabbit', 'monkey' => 'monkey']],
            ],
            [
                'world' => 'animal-world', 'type' => 'parent_baby_matching', 'age' => '4-5', 'diff' => 'medium', 'sticker' => 'sticker_animal_families',
                'en' => ['Match Babies & Animal Homes', 'Help each cute animal find their family or home!', 'A bird lives in a nest, a fish swims in water!', 'Everyone is safe at home!'],
                'hi' => ['बच्चे और जानवरों के घर मिलाएँ', 'हर जानवर को उसके परिवार या घर से मिलाएँ!', 'चिड़िया घोंसले में और मछली पानी में रहती है।', 'वाह! सब अपने घर पहुँच गए!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'parent_baby_matching',
                    'left' => [
                        ['id' => 'bird', 'emoji' => '🐦', 'label_en' => 'Bird', 'label_hi' => 'चिड़िया'],
                        ['id' => 'fish', 'emoji' => '🐟', 'label_en' => 'Fish', 'label_hi' => 'मछली'],
                        ['id' => 'dog', 'emoji' => '🐶', 'label_en' => 'Dog', 'label_hi' => 'कुत्ता'],
                    ],
                    'right' => [
                        ['id' => 'water', 'emoji' => '🌊', 'label_en' => 'Water', 'label_hi' => 'पानी'],
                        ['id' => 'puppy', 'emoji' => '🐕', 'label_en' => 'Dog House', 'label_hi' => 'घर'],
                        ['id' => 'nest', 'emoji' => '🪺', 'label_en' => 'Nest', 'label_hi' => 'घोंसला'],
                    ],
                ],
                'answer' => ['type' => 'pairs', 'pairs' => ['bird' => 'nest', 'fish' => 'water', 'dog' => 'puppy']],
            ],

            // ================= MY WORLD (5) =================
            [
                'world' => 'my-world', 'type' => 'object_exploration', 'age' => '2-3', 'diff' => 'easy', 'sticker' => 'sticker_fruit_bowl',
                'en' => ['Explore Yummy Fruits!', 'Tap every fruit to hear its name and explore!', 'Tap Apple, Mango, Banana, and Grapes.', 'Yum! You explored all the fruits!'],
                'hi' => ['मीठे फल पहचानें!', 'हर फल पर टैप करें और उसका नाम सुनें!', 'सेब, आम, केला और अंगूर पर टैप करें।', 'वाह! आपने सभी फल पहचान लिए!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'object_exploration',
                    'items' => [
                        ['id' => 'apple', 'emoji' => '🍎', 'label_en' => 'Apple', 'label_hi' => 'सेब'],
                        ['id' => 'mango', 'emoji' => '🥭', 'label_en' => 'Mango', 'label_hi' => 'आम'],
                        ['id' => 'banana', 'emoji' => '🍌', 'label_en' => 'Banana', 'label_hi' => 'केला'],
                        ['id' => 'grapes', 'emoji' => '🍇', 'label_en' => 'Grapes', 'label_hi' => 'अंगूर'],
                    ],
                ],
                'answer' => ['type' => 'explore_all', 'count' => 4],
            ],
            [
                'world' => 'my-world', 'type' => 'object_exploration', 'age' => '2-3', 'diff' => 'easy', 'sticker' => 'sticker_veggies',
                'en' => ['Healthy Vegetables!', 'Tap all four healthy vegetables to learn them!', 'Carrot, Potato, Tomato, and Corn.', 'Super! Healthy veggies make us strong!'],
                'hi' => ['ताज़ी सब्ज़ियाँ!', 'चारों सब्ज़ियों पर टैप करके उनके नाम सुनें!', 'गाजर, आलू, टमाटर और भुट्टा।', 'बहुत बढ़िया! सब्ज़ियाँ हमें मज़बूत बनाती हैं!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'object_exploration',
                    'items' => [
                        ['id' => 'carrot', 'emoji' => '🥕', 'label_en' => 'Carrot', 'label_hi' => 'गाजर'],
                        ['id' => 'potato', 'emoji' => '🥔', 'label_en' => 'Potato', 'label_hi' => 'आलू'],
                        ['id' => 'tomato', 'emoji' => '🍅', 'label_en' => 'Tomato', 'label_hi' => 'टमाटर'],
                        ['id' => 'corn', 'emoji' => '🌽', 'label_en' => 'Corn', 'label_hi' => 'भुट्टा'],
                    ],
                ],
                'answer' => ['type' => 'explore_all', 'count' => 4],
            ],
            [
                'world' => 'my-world', 'type' => 'object_exploration', 'age' => '2-3', 'diff' => 'easy', 'sticker' => 'sticker_body_parts',
                'en' => ['Know Your Body Parts!', 'Tap Eyes, Ears, Nose, and Hands to hear each one!', 'Wiggle your hands and blink your eyes!', 'Great job learning your body parts!'],
                'hi' => ['शरीर के अंग!', 'आँख, कान, नाक और हाथ पर टैप करके सीखें!', 'अपने हाथ हिलाएँ और नाम सुनें!', 'शाबाश! बहुत अच्छे से सीखा!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'object_exploration',
                    'items' => [
                        ['id' => 'eyes', 'emoji' => '👀', 'label_en' => 'Eyes', 'label_hi' => 'आँखें'],
                        ['id' => 'ear', 'emoji' => '👂', 'label_en' => 'Ear', 'label_hi' => 'कान'],
                        ['id' => 'nose', 'emoji' => '👃', 'label_en' => 'Nose', 'label_hi' => 'नाक'],
                        ['id' => 'hand', 'emoji' => '✋', 'label_en' => 'Hand', 'label_hi' => 'हाथ'],
                    ],
                ],
                'answer' => ['type' => 'explore_all', 'count' => 4],
            ],
            [
                'world' => 'my-world', 'type' => 'drag_and_drop', 'age' => '3-4', 'diff' => 'medium', 'sticker' => 'sticker_object_uses',
                'en' => ['What Do We Use Them For?', 'Match Spoon, Brush, and Umbrella with how we use them!', 'Umbrella keeps us dry in the rain!', 'Smart thinking! Every match is right!'],
                'hi' => ['वस्तुओं का सही उपयोग', 'चम्मच, ब्रश और छाते को उनके सही काम से मिलाएँ!', 'बारिश में छाता बचाता है!', 'वाह! बिल्कुल सही मिलान!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'drag_and_drop',
                    'items' => [
                        ['id' => 'umbrella', 'emoji' => '☂️', 'label_en' => 'Umbrella', 'label_hi' => 'छाता', 'target_id' => 'rain'],
                        ['id' => 'spoon', 'emoji' => '🥄', 'label_en' => 'Spoon', 'label_hi' => 'चम्मच', 'target_id' => 'eat'],
                        ['id' => 'toothbrush', 'emoji' => '🪥', 'label_en' => 'Brush', 'label_hi' => 'ब्रश', 'target_id' => 'teeth'],
                    ],
                    'targets' => [
                        ['id' => 'eat', 'emoji' => '🥣', 'label_en' => 'Eating', 'label_hi' => 'खाना'],
                        ['id' => 'rain', 'emoji' => '🌧️', 'label_en' => 'Rainy Day', 'label_hi' => 'बारिश'],
                        ['id' => 'teeth', 'emoji' => '😁', 'label_en' => 'Clean Teeth', 'label_hi' => 'दाँत साफ'],
                    ],
                ],
                'answer' => ['type' => 'mappings', 'mappings' => ['umbrella' => 'rain', 'spoon' => 'eat', 'toothbrush' => 'teeth']],
            ],
            [
                'world' => 'my-world', 'type' => 'find_color', 'age' => '3-4', 'diff' => 'easy', 'sticker' => 'sticker_school_bus',
                'en' => ['Spot the Vehicle!', 'Beep beep! Tap the big School Bus!', 'Look for yellow wheels driving on the road.', 'Honk honk! You found the Bus!'],
                'hi' => ['वाहन पहचानें!', 'पीं-पीं! स्कूल बस पर टैप करें!', 'सड़क पर चलने वाली पीली बस ढूँढें।', 'शाबाश! यही बस है!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'find_color',
                    'target_color' => 'bus', 'target_hex' => '#FACC15',
                    'choices' => [
                        ['id' => 'bus', 'emoji' => '🚌', 'label_en' => 'Bus', 'label_hi' => 'बस', 'color_key' => 'bus', 'color_hex' => '#FACC15'],
                        ['id' => 'train', 'emoji' => '🚂', 'label_en' => 'Train', 'label_hi' => 'रेलगाड़ी', 'color_key' => 'train', 'color_hex' => '#38BDF8'],
                        ['id' => 'plane', 'emoji' => '✈️', 'label_en' => 'Airplane', 'label_hi' => 'हवाई जहाज़', 'color_key' => 'plane', 'color_hex' => '#A78BFA'],
                    ],
                ],
                'answer' => ['type' => 'choice', 'correct_id' => 'bus'],
            ],

            // ================= PUZZLE WORLD (5) =================
            [
                'world' => 'puzzle-world', 'type' => 'memory_matching', 'age' => '4-5', 'diff' => 'medium', 'sticker' => 'sticker_memory_champ',
                'en' => ['Memory Matching Cards', 'Flip cards to find matching animal pairs!', 'Remember where each cute animal hides!', 'What a sharp memory!'],
                'hi' => ['मेमोरी कार्ड मिलान', 'कार्ड पलटकर एक जैसे जानवर मिलाएँ!', 'याद रखें कौन सा जानवर कहाँ छिपा है!', 'वाह! आपकी याददाश्त कमाल है!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'memory_matching',
                    'pairs' => [
                        ['id' => 'cat', 'emoji' => '🐱', 'label_en' => 'Cat', 'label_hi' => 'बिल्ली'],
                        ['id' => 'dog', 'emoji' => '🐶', 'label_en' => 'Dog', 'label_hi' => 'कुत्ता'],
                        ['id' => 'star', 'emoji' => '⭐', 'label_en' => 'Star', 'label_hi' => 'तारा'],
                    ],
                ],
                'answer' => ['type' => 'memory', 'pairs_count' => 3],
            ],
            [
                'world' => 'puzzle-world', 'type' => 'picture_puzzle', 'age' => '3-4', 'diff' => 'easy', 'sticker' => 'sticker_odd_one',
                'en' => ['Find the Different One', 'Three items are yummy fruits — tap the ONE that is different!', 'Apple, Banana, Mango are fruits. Which one flies in the sky?', 'Clever! The Airplane is different!'],
                'hi' => ['अलग वस्तु ढूँढें', 'तीन फल हैं — जो एक अलग है उस पर टैप करें!', 'सेब, केला, आम फल हैं। कौन आसमान में उड़ता है?', 'बहुत तेज़! हवाई जहाज़ अलग है!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'picture_puzzle',
                    'mode' => 'odd_one_out',
                    'items' => [
                        ['id' => 'apple', 'emoji' => '🍎', 'label_en' => 'Apple', 'label_hi' => 'सेब'],
                        ['id' => 'banana', 'emoji' => '🍌', 'label_en' => 'Banana', 'label_hi' => 'केला'],
                        ['id' => 'plane', 'emoji' => '✈️', 'label_en' => 'Airplane', 'label_hi' => 'हवाई जहाज़'],
                        ['id' => 'mango', 'emoji' => '🥭', 'label_en' => 'Mango', 'label_hi' => 'आम'],
                    ],
                ],
                'answer' => ['type' => 'odd_one', 'correct_id' => 'plane'],
            ],
            [
                'world' => 'puzzle-world', 'type' => 'tracing', 'age' => '4-5', 'diff' => 'easy', 'sticker' => 'sticker_trace_circle',
                'en' => ['Trace the Circle!', 'Trace around the dotted circle with your finger!', 'Follow the round glowing dots slowly.', 'Smooth drawing! You traced the circle!'],
                'hi' => ['गोला ट्रेस करें!', 'अपनी उँगली से बिंदुओं वाले गोले पर रेखा बनाएँ!', 'चमकते बिंदुओं के साथ गोल घुमाएँ।', 'वाह! आपने बहुत सुंदर गोला बनाया!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'tracing',
                    'shape' => 'circle', 'stroke_color' => '#4F46E5',
                ],
                'answer' => ['type' => 'trace', 'shape' => 'circle'],
            ],
            [
                'world' => 'puzzle-world', 'type' => 'tracing', 'age' => '4-5', 'diff' => 'medium', 'sticker' => 'sticker_trace_star',
                'en' => ['Trace the Zigzag & Triangle', 'Draw along the dotted triangle lines!', 'Slide your finger from dot to dot.', 'Super artist! Triangle traced!'],
                'hi' => ['त्रिभुज ट्रेस करें!', 'बिंदुओं वाले त्रिभुज पर उँगली चलाएँ!', 'एक बिंदु से दूसरे बिंदु तक रेखा मिलाएँ।', 'वाह कलाकार! त्रिभुज पूरा हुआ!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'tracing',
                    'shape' => 'triangle', 'stroke_color' => '#EC4899',
                ],
                'answer' => ['type' => 'trace', 'shape' => 'triangle'],
            ],
            [
                'world' => 'puzzle-world', 'type' => 'color_filling', 'age' => '3-4', 'diff' => 'easy', 'sticker' => 'sticker_rocket_paint',
                'en' => ['Color Milo’s Rocket!', 'Paint the space rocket in bright colors!', 'Pick colors and tap the nose, body, and fins.', '3-2-1 Blast off! Amazing rocket!'],
                'hi' => ['रॉकेट में रंग भरें!', 'माइलो के अंतरिक्ष रॉकेट को चमकदार रंगों से सजाएँ!', 'रंग चुनकर रॉकेट के भागों पर टैप करें।', '3-2-1 उड़ान! कमाल का रॉकेट!'],
                'config' => [
                    'schema_version' => 1, 'activity_type' => 'color_filling',
                    'template_key' => 'rocket', 'min_regions_to_complete' => 4,
                    'palette' => ['#EF4444', '#3B82F6', '#FACC15', '#22C55E', '#FB923C', '#EC4899'],
                ],
                'answer' => ['type' => 'coloring', 'min_regions' => 4],
            ],
        ];

        $latestRelease = AppRelease::query()
            ->where('status', AppRelease::STATUS_PUBLISHED)
            ->orderByDesc('version_number')
            ->first();
        $release = AppRelease::create([
            'version_number' => $latestRelease ? ($latestRelease->version_number + 1) : 2,
            'release_notes' => 'Initial Toddler Edition 30+ Activities Release',
            'min_renderer_version' => 1,
            'manifest_checksum' => hash('sha256', 'toddler-edition-v1'),
            'status' => AppRelease::STATUS_PUBLISHED,
            'published_by' => $admin ? $admin->id : null,
            'published_at' => now(),
        ]);

        $firstClass = SchoolClass::orderBy('id')->first();
        foreach ($samples as $idx => $s) {
            if (in_array($s['sticker'], $existingStickers, true)) {
                continue;
            }
            $world = $worlds[$s['world']];
            $type = $types[$s['type']];

            $activity = Activity::create([
                'uuid' => (string) Str::uuid(),
                'learning_world_id' => $world->id,
                'activity_type_id' => $type->id,
                'class_id' => $firstClass ? $firstClass->id : null,
                'age_group' => $s['age'],
                'difficulty' => $s['diff'],
                'status' => Activity::STATUS_PUBLISHED,
                'character_id' => $milo ? $milo->id : null,
                'stars_reward' => 2,
                'sticker_key' => $s['sticker'],
                'current_version' => 1,
                'sort_order' => $idx + 1,
                'created_by' => $admin ? $admin->id : null,
                'approved_by' => $admin ? $admin->id : null,
                'published_at' => now(),
            ]);

            ActivityTranslation::create([
                'activity_id' => $activity->id,
                'language_code' => 'en',
                'title' => $s['en'][0],
                'instruction_text' => $s['en'][1],
                'hint_text' => $s['en'][2],
                'positive_feedback' => $s['en'][3],
            ]);

            ActivityTranslation::create([
                'activity_id' => $activity->id,
                'language_code' => 'hi',
                'title' => $s['hi'][0],
                'instruction_text' => $s['hi'][1],
                'hint_text' => $s['hi'][2],
                'positive_feedback' => $s['hi'][3],
            ]);

            ActivityConfiguration::create([
                'activity_id' => $activity->id,
                'schema_version' => 1,
                'renderer_version' => 1,
                'config_json' => $s['config'],
                'milo_settings_json' => [
                    'intro_state' => 'waving',
                    'success_state' => 'celebrating',
                    'encourage_state' => 'encouraging',
                ],
            ]);

            ActivityAnswer::create([
                'activity_id' => $activity->id,
                'answer_type' => $s['answer']['type'],
                'answer_json' => $s['answer'],
            ]);

            $snapshot = [
                'id' => $activity->id,
                'uuid' => $activity->uuid,
                'activity_type' => $type->slug,
                'config_json' => $s['config'],
            ];
            $checksum = hash('sha256', json_encode($snapshot));

            $ver = ActivityVersion::create([
                'activity_id' => $activity->id,
                'version_number' => 1,
                'snapshot_json' => $snapshot,
                'checksum_sha256' => $checksum,
                'is_published' => true,
                'created_by' => $admin ? $admin->id : null,
                'published_at' => now(),
            ]);

            ReleaseActivity::create([
                'app_release_id' => $release->id,
                'activity_id' => $activity->id,
                'activity_version_id' => $ver->id,
                'age_group' => $activity->age_group,
                'change_type' => 'added',
                'is_deleted_tombstone' => false,
                'payload_checksum' => $checksum,
            ]);
        }
    }
}
