<?php

use App\Models\EditorComponent;
use App\Models\InteractionTemplate;
use App\Models\InteractionType;
use Illuminate\Database\Seeder;

class InteractionTypeSeeder extends Seeder
{
    public function run()
    {
        $types = [
            [
                'slug' => 'object_counting',
                'name_en' => 'Object Counting',
                'name_hi' => 'वस्तु गिनती',
                'description' => 'Tap and count visual objects on the canvas and select or enter the total count.',
                'current_schema_version' => 1,
                'min_renderer_version' => 1,
                'json_schema' => [
                    'type' => 'object',
                    'required' => ['schema_version', 'interaction_type', 'renderer_version', 'objects', 'answer'],
                    'properties' => [
                        'schema_version' => ['type' => 'integer', 'minimum' => 1],
                        'interaction_type' => ['const' => 'object_counting'],
                        'renderer_version' => ['type' => 'integer', 'minimum' => 1],
                        'objects' => ['type' => 'array', 'minItems' => 1],
                        'answer' => ['type' => 'object', 'required' => ['type', 'correct_value']],
                    ],
                ],
                'template' => [
                    'slug' => 'counting_apples_basic',
                    'name_en' => 'Count Fruits on Tree',
                    'name_hi' => 'फल गिनें',
                    'default_config' => [
                        'schema_version' => 1,
                        'interaction_type' => 'object_counting',
                        'renderer_version' => 1,
                        'canvas' => ['background' => '#FEF3C7', 'width' => 360, 'height' => 420],
                        'objects' => [
                            ['id' => 'apple_1', 'asset_key' => 'red_apple', 'label_en' => 'Apple', 'label_hi' => 'सेब', 'position' => ['x' => 50, 'y' => 120], 'size' => ['w' => 64, 'h' => 64], 'interactive' => true],
                            ['id' => 'apple_2', 'asset_key' => 'red_apple', 'label_en' => 'Apple', 'label_hi' => 'सेब', 'position' => ['x' => 150, 'y' => 110], 'size' => ['w' => 64, 'h' => 64], 'interactive' => true],
                            ['id' => 'apple_3', 'asset_key' => 'red_apple', 'label_en' => 'Apple', 'label_hi' => 'सेब', 'position' => ['x' => 250, 'y' => 130], 'size' => ['w' => 64, 'h' => 64], 'interactive' => true],
                        ],
                        'answer' => ['type' => 'number', 'correct_value' => 3],
                    ],
                ],
            ],
            [
                'slug' => 'drag_drop',
                'name_en' => 'Drag and Drop',
                'name_hi' => 'खींचें और छोड़ें',
                'description' => 'Drag visual cards or objects into the matching target drop zones.',
                'current_schema_version' => 1,
                'min_renderer_version' => 1,
                'json_schema' => [
                    'type' => 'object',
                    'required' => ['schema_version', 'interaction_type', 'renderer_version', 'draggables', 'drop_zones', 'answer'],
                ],
                'template' => [
                    'slug' => 'drag_drop_categories',
                    'name_en' => 'Sort into Baskets',
                    'name_hi' => 'टोकरियों में छाँटें',
                    'default_config' => [
                        'schema_version' => 1,
                        'interaction_type' => 'drag_drop',
                        'renderer_version' => 1,
                        'canvas' => ['background' => '#EFF6FF', 'width' => 360, 'height' => 420],
                        'draggables' => [
                            ['id' => 'item_1', 'asset_key' => 'lion', 'label_en' => 'Lion', 'label_hi' => 'शेर', 'position' => ['x' => 40, 'y' => 60]],
                            ['id' => 'item_2', 'asset_key' => 'mango', 'label_en' => 'Mango', 'label_hi' => 'आम', 'position' => ['x' => 180, 'y' => 60]],
                        ],
                        'drop_zones' => [
                            ['id' => 'zone_animal', 'label_en' => 'Animals', 'label_hi' => 'जानवर', 'position' => ['x' => 30, 'y' => 260], 'size' => ['w' => 140, 'h' => 110]],
                            ['id' => 'zone_fruit', 'label_en' => 'Fruits', 'label_hi' => 'फल', 'position' => ['x' => 190, 'y' => 260], 'size' => ['w' => 140, 'h' => 110]],
                        ],
                        'answer' => ['type' => 'mappings', 'mappings' => ['item_1' => 'zone_animal', 'item_2' => 'zone_fruit']],
                    ],
                ],
            ],
            [
                'slug' => 'sequence_puzzle',
                'name_en' => 'Sequence Puzzles',
                'name_hi' => 'क्रम पहेली',
                'description' => 'Arrange numbers, words, or steps in the correct logical sequence.',
                'current_schema_version' => 1,
                'min_renderer_version' => 1,
                'json_schema' => [
                    'type' => 'object',
                    'required' => ['schema_version', 'interaction_type', 'renderer_version', 'items', 'answer'],
                ],
                'template' => [
                    'slug' => 'number_order_ascending',
                    'name_en' => 'Ascending Number Order',
                    'name_hi' => 'बढ़ते क्रम में संख्याएँ',
                    'default_config' => [
                        'schema_version' => 1,
                        'interaction_type' => 'sequence_puzzle',
                        'renderer_version' => 1,
                        'canvas' => ['background' => '#F5F3FF', 'width' => 360, 'height' => 420],
                        'items' => [
                            ['id' => 'n_3', 'label_en' => '3', 'label_hi' => '3', 'asset_key' => 'number_block'],
                            ['id' => 'n_1', 'label_en' => '1', 'label_hi' => '1', 'asset_key' => 'number_block'],
                            ['id' => 'n_2', 'label_en' => '2', 'label_hi' => '2', 'asset_key' => 'number_block'],
                        ],
                        'answer' => ['type' => 'order', 'correct_order' => ['n_1', 'n_2', 'n_3']],
                    ],
                ],
            ],
            [
                'slug' => 'interactive_matching',
                'name_en' => 'Interactive Matching',
                'name_hi' => 'इंटरैक्टिव मिलान',
                'description' => 'Connect left-column visual items to matching right-column targets.',
                'current_schema_version' => 1,
                'min_renderer_version' => 1,
                'json_schema' => [
                    'type' => 'object',
                    'required' => ['schema_version', 'interaction_type', 'renderer_version', 'left_items', 'right_items', 'answer'],
                ],
                'template' => [
                    'slug' => 'animal_home_matching',
                    'name_en' => 'Visual Pair Matching',
                    'name_hi' => 'चित्र जोड़ी मिलान',
                    'default_config' => [
                        'schema_version' => 1,
                        'interaction_type' => 'interactive_matching',
                        'renderer_version' => 1,
                        'canvas' => ['background' => '#ECFDF5', 'width' => 360, 'height' => 420],
                        'left_items' => [
                            ['id' => 'l1', 'label_en' => 'Circle', 'label_hi' => 'वृत्त', 'asset_key' => 'shape_circle'],
                            ['id' => 'l2', 'label_en' => 'Triangle', 'label_hi' => 'त्रिभुज', 'asset_key' => 'shape_triangle'],
                        ],
                        'right_items' => [
                            ['id' => 'r2', 'label_en' => '3 Sides', 'label_hi' => '3 भुजाएँ'],
                            ['id' => 'r1', 'label_en' => '0 Corners', 'label_hi' => '0 कोने'],
                        ],
                        'answer' => ['type' => 'pairs', 'pairs' => ['l1' => 'r1', 'l2' => 'r2']],
                    ],
                ],
            ],
            [
                'slug' => 'object_exploration',
                'name_en' => 'Object Exploration',
                'name_hi' => 'वस्तु अन्वेषण',
                'description' => 'Tap specific objects in an interactive scene to discover and identify targets.',
                'current_schema_version' => 1,
                'min_renderer_version' => 1,
                'json_schema' => [
                    'type' => 'object',
                    'required' => ['schema_version', 'interaction_type', 'renderer_version', 'hotspots', 'answer'],
                ],
                'template' => [
                    'slug' => 'scene_spot_target',
                    'name_en' => 'Find Target Objects',
                    'name_hi' => 'सही वस्तु खोजें',
                    'default_config' => [
                        'schema_version' => 1,
                        'interaction_type' => 'object_exploration',
                        'renderer_version' => 1,
                        'canvas' => ['background' => '#FFF7ED', 'width' => 360, 'height' => 420],
                        'hotspots' => [
                            ['id' => 'h_star', 'asset_key' => 'shape_star', 'label_en' => 'Star', 'label_hi' => 'तारा', 'position' => ['x' => 70, 'y' => 140], 'size' => ['w' => 70, 'h' => 70]],
                            ['id' => 'h_square', 'asset_key' => 'shape_square', 'label_en' => 'Square', 'label_hi' => 'वर्ग', 'position' => ['x' => 210, 'y' => 140], 'size' => ['w' => 70, 'h' => 70]],
                        ],
                        'answer' => ['type' => 'selection', 'target_ids' => ['h_star']],
                    ],
                ],
            ],
            [
                'slug' => 'math_blocks',
                'name_en' => 'Interactive Mathematics Blocks',
                'name_hi' => 'गणित ब्लॉक',
                'description' => 'Manipulate tens/ones or operation blocks to solve visual arithmetic equations.',
                'current_schema_version' => 1,
                'min_renderer_version' => 1,
                'json_schema' => [
                    'type' => 'object',
                    'required' => ['schema_version', 'interaction_type', 'renderer_version', 'expression', 'answer'],
                ],
                'template' => [
                    'slug' => 'addition_blocks_basic',
                    'name_en' => 'Block Addition Builder',
                    'name_hi' => 'ब्लॉक जोड़ निर्माण',
                    'default_config' => [
                        'schema_version' => 1,
                        'interaction_type' => 'math_blocks',
                        'renderer_version' => 1,
                        'canvas' => ['background' => '#EEF2FF', 'width' => 360, 'height' => 420],
                        'expression' => ['left' => 4, 'operator' => '+', 'right' => 3],
                        'blocks' => [
                            ['id' => 'b_left', 'count' => 4, 'color' => '#4F46E5'],
                            ['id' => 'b_right', 'count' => 3, 'color' => '#10B981'],
                        ],
                        'answer' => ['type' => 'number', 'correct_value' => 7],
                    ],
                ],
            ],
            [
                'slug' => 'character_quiz',
                'name_en' => 'Character-Based Quiz',
                'name_hi' => 'पात्र आधारित प्रश्नोत्तरी',
                'description' => 'Milo asks a guided visual story question with animated reactions per choice.',
                'current_schema_version' => 1,
                'min_renderer_version' => 1,
                'json_schema' => [
                    'type' => 'object',
                    'required' => ['schema_version', 'interaction_type', 'renderer_version', 'choices', 'answer'],
                ],
                'template' => [
                    'slug' => 'milo_story_quiz',
                    'name_en' => 'Milo Story Question',
                    'name_hi' => 'माइलो कहानी प्रश्न',
                    'default_config' => [
                        'schema_version' => 1,
                        'interaction_type' => 'character_quiz',
                        'renderer_version' => 1,
                        'canvas' => ['background' => '#F0FDF4', 'width' => 360, 'height' => 420],
                        'character_slug' => 'milo',
                        'prompt_en' => 'Help Milo pick the healthy fruit!',
                        'prompt_hi' => 'स्वस्थ फल चुनने में माइलो की मदद करें!',
                        'choices' => [
                            ['id' => 'c1', 'asset_key' => 'red_apple', 'label_en' => 'Apple', 'label_hi' => 'सेब'],
                            ['id' => 'c2', 'asset_key' => 'candy', 'label_en' => 'Candy', 'label_hi' => 'टॉफी'],
                        ],
                        'answer' => ['type' => 'choice', 'correct_choice_id' => 'c1'],
                    ],
                ],
            ],
        ];

        $components = [
            ['component_key' => 'apple_object', 'category' => 'fruit', 'label_en' => 'Red Apple', 'label_hi' => 'लाल सेब', 'icon_name' => 'apple', 'default_props' => ['asset_key' => 'red_apple', 'w' => 64, 'h' => 64, 'interactive' => true], 'prop_schema' => ['x' => 'number', 'y' => 'number', 'w' => 'number', 'h' => 'number'], 'sort_order' => 1],
            ['component_key' => 'mango_object', 'category' => 'fruit', 'label_en' => 'Mango', 'label_hi' => 'आम', 'icon_name' => 'citrus', 'default_props' => ['asset_key' => 'mango', 'w' => 64, 'h' => 64, 'interactive' => true], 'prop_schema' => ['x' => 'number', 'y' => 'number', 'w' => 'number', 'h' => 'number'], 'sort_order' => 2],
            ['component_key' => 'lion_object', 'category' => 'animal', 'label_en' => 'Lion', 'label_hi' => 'शेर', 'icon_name' => 'cat', 'default_props' => ['asset_key' => 'lion', 'w' => 72, 'h' => 72, 'interactive' => true], 'prop_schema' => ['x' => 'number', 'y' => 'number', 'w' => 'number', 'h' => 'number'], 'sort_order' => 3],
            ['component_key' => 'elephant_object', 'category' => 'animal', 'label_en' => 'Elephant', 'label_hi' => 'हाथी', 'icon_name' => 'paw', 'default_props' => ['asset_key' => 'elephant', 'w' => 72, 'h' => 72, 'interactive' => true], 'prop_schema' => ['x' => 'number', 'y' => 'number', 'w' => 'number', 'h' => 'number'], 'sort_order' => 4],
            ['component_key' => 'circle_shape', 'category' => 'shape', 'label_en' => 'Circle', 'label_hi' => 'वृत्त', 'icon_name' => 'circle', 'default_props' => ['asset_key' => 'shape_circle', 'color' => '#3B82F6', 'w' => 68, 'h' => 68], 'prop_schema' => ['x' => 'number', 'y' => 'number', 'color' => 'color'], 'sort_order' => 5],
            ['component_key' => 'triangle_shape', 'category' => 'shape', 'label_en' => 'Triangle', 'label_hi' => 'त्रिभुज', 'icon_name' => 'triangle', 'default_props' => ['asset_key' => 'shape_triangle', 'color' => '#F59E0B', 'w' => 68, 'h' => 68], 'prop_schema' => ['x' => 'number', 'y' => 'number', 'color' => 'color'], 'sort_order' => 6],
            ['component_key' => 'star_shape', 'category' => 'shape', 'label_en' => 'Star', 'label_hi' => 'तारा', 'icon_name' => 'star', 'default_props' => ['asset_key' => 'shape_star', 'color' => '#EAB308', 'w' => 68, 'h' => 68], 'prop_schema' => ['x' => 'number', 'y' => 'number', 'color' => 'color'], 'sort_order' => 7],
            ['component_key' => 'number_block', 'category' => 'number_block', 'label_en' => 'Number Block', 'label_hi' => 'संख्या ब्लॉक', 'icon_name' => 'hash', 'default_props' => ['asset_key' => 'number_block', 'value' => 1, 'color' => '#4F46E5', 'w' => 60, 'h' => 60], 'prop_schema' => ['value' => 'number', 'color' => 'color'], 'sort_order' => 8],
            ['component_key' => 'text_label', 'category' => 'text', 'label_en' => 'Text Label', 'label_hi' => 'पाठ लेबल', 'icon_name' => 'type', 'default_props' => ['label_en' => 'Tap here', 'label_hi' => 'यहाँ टैप करें', 'fontSize' => 16, 'w' => 140, 'h' => 40], 'prop_schema' => ['label_en' => 'string', 'label_hi' => 'string'], 'sort_order' => 9],
            ['component_key' => 'answer_zone', 'category' => 'answer_zone', 'label_en' => 'Answer Drop Zone', 'label_hi' => 'उत्तर क्षेत्र', 'icon_name' => 'square-dashed', 'default_props' => ['label_en' => 'Drop Here', 'label_hi' => 'यहाँ रखें', 'w' => 140, 'h' => 100], 'prop_schema' => ['label_en' => 'string', 'label_hi' => 'string'], 'sort_order' => 10],
            ['component_key' => 'draggable_card', 'category' => 'draggable', 'label_en' => 'Draggable Card', 'label_hi' => 'खींचने योग्य कार्ड', 'icon_name' => 'move', 'default_props' => ['label_en' => 'Item', 'label_hi' => 'वस्तु', 'w' => 100, 'h' => 60], 'prop_schema' => ['label_en' => 'string', 'label_hi' => 'string'], 'sort_order' => 11],
            ['component_key' => 'milo_widget', 'category' => 'character', 'label_en' => 'Milo Character', 'label_hi' => 'माइलो पात्र', 'icon_name' => 'smile', 'default_props' => ['character_slug' => 'milo', 'state' => 'talking', 'w' => 96, 'h' => 96], 'prop_schema' => ['state' => 'string'], 'sort_order' => 12],
            ['component_key' => 'audio_button', 'category' => 'audio', 'label_en' => 'Audio Prompt', 'label_hi' => 'ऑडियो बटन', 'icon_name' => 'volume-2', 'default_props' => ['label_en' => 'Listen', 'label_hi' => 'सुनें', 'w' => 56, 'h' => 56], 'prop_schema' => ['audio_url' => 'string'], 'sort_order' => 13],
            ['component_key' => 'image_card', 'category' => 'image', 'label_en' => 'Image Asset', 'label_hi' => 'चित्र कार्ड', 'icon_name' => 'image', 'default_props' => ['asset_key' => 'custom_image', 'w' => 88, 'h' => 88], 'prop_schema' => ['media_id' => 'number'], 'sort_order' => 14],
        ];

        $componentModels = [];
        foreach ($components as $comp) {
            $comp['is_active'] = true;
            $componentModels[$comp['component_key']] = EditorComponent::updateOrCreate(
                ['component_key' => $comp['component_key']],
                $comp
            );
        }

        foreach ($types as $typeData) {
            $templateData = $typeData['template'];
            unset($typeData['template']);
            $typeData['is_active'] = true;

            $type = InteractionType::updateOrCreate(['slug' => $typeData['slug']], $typeData);

            $templateData['interaction_type_id'] = $type->id;
            $templateData['schema_version'] = 1;
            $templateData['is_active'] = true;
            InteractionTemplate::updateOrCreate(['slug' => $templateData['slug']], $templateData);

            $type->components()->syncWithoutDetaching(collect($componentModels)->pluck('id')->all());
        }
    }
}
