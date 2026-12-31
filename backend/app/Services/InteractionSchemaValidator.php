<?php

namespace App\Services;

use Illuminate\Validation\ValidationException;

class InteractionSchemaValidator
{
    const SUPPORTED_TYPES = [
        'object_counting',
        'drag_drop',
        'sequence_puzzle',
        'interactive_matching',
        'object_exploration',
        'math_blocks',
        'character_quiz',
    ];

    /**
     * Validate interaction config against schema_version 1 rules and block arbitrary code/scripts.
     *
     * @param string $interactionType
     * @param array $config
     * @return array
     * @throws ValidationException
     */
    public function validate($interactionType, array $config)
    {
        if (!in_array($interactionType, self::SUPPORTED_TYPES, true)) {
            throw ValidationException::withMessages([
                'interaction_type' => ['Unsupported interaction type: ' . $interactionType],
            ]);
        }

        $this->rejectUnsafePayloads($config);

        if (empty($config['schema_version']) || (int) $config['schema_version'] < 1) {
            throw ValidationException::withMessages([
                'config_json.schema_version' => ['schema_version >= 1 is required.'],
            ]);
        }

        if (($config['interaction_type'] ?? null) !== $interactionType) {
            throw ValidationException::withMessages([
                'config_json.interaction_type' => ['config_json.interaction_type must match ' . $interactionType . '.'],
            ]);
        }

        if (!isset($config['answer']) || !is_array($config['answer'])) {
            throw ValidationException::withMessages([
                'config_json.answer' => ['Interactive configuration must include an answer object.'],
            ]);
        }

        switch ($interactionType) {
            case 'object_counting':
                $this->validateObjectCounting($config);
                break;
            case 'drag_drop':
                $this->validateDragDrop($config);
                break;
            case 'sequence_puzzle':
                $this->validateSequencePuzzle($config);
                break;
            case 'interactive_matching':
                $this->validateInteractiveMatching($config);
                break;
            case 'object_exploration':
                $this->validateObjectExploration($config);
                break;
            case 'math_blocks':
                $this->validateMathBlocks($config);
                break;
            case 'character_quiz':
                $this->validateCharacterQuiz($config);
                break;
        }

        return $config;
    }

    protected function validateObjectCounting(array $config)
    {
        if (empty($config['objects']) || !is_array($config['objects'])) {
            throw ValidationException::withMessages([
                'config_json.objects' => ['object_counting requires a non-empty objects array.'],
            ]);
        }
        if (!isset($config['answer']['correct_value']) || !is_numeric($config['answer']['correct_value'])) {
            throw ValidationException::withMessages([
                'config_json.answer.correct_value' => ['object_counting requires numeric answer.correct_value.'],
            ]);
        }
    }

    protected function validateDragDrop(array $config)
    {
        if (empty($config['draggables']) || empty($config['drop_zones'])) {
            throw ValidationException::withMessages([
                'config_json' => ['drag_drop requires draggables and drop_zones arrays.'],
            ]);
        }
        if (empty($config['answer']['mappings']) || !is_array($config['answer']['mappings'])) {
            throw ValidationException::withMessages([
                'config_json.answer.mappings' => ['drag_drop requires answer.mappings.'],
            ]);
        }
    }

    protected function validateSequencePuzzle(array $config)
    {
        if (empty($config['items']) || !is_array($config['items'])) {
            throw ValidationException::withMessages([
                'config_json.items' => ['sequence_puzzle requires an items array.'],
            ]);
        }
        if (empty($config['answer']['correct_order']) || !is_array($config['answer']['correct_order'])) {
            throw ValidationException::withMessages([
                'config_json.answer.correct_order' => ['sequence_puzzle requires answer.correct_order.'],
            ]);
        }
    }

    protected function validateInteractiveMatching(array $config)
    {
        if (empty($config['left_items']) || empty($config['right_items'])) {
            throw ValidationException::withMessages([
                'config_json' => ['interactive_matching requires left_items and right_items.'],
            ]);
        }
        if (empty($config['answer']['pairs']) || !is_array($config['answer']['pairs'])) {
            throw ValidationException::withMessages([
                'config_json.answer.pairs' => ['interactive_matching requires answer.pairs.'],
            ]);
        }
    }

    protected function validateObjectExploration(array $config)
    {
        if (empty($config['hotspots']) || !is_array($config['hotspots'])) {
            throw ValidationException::withMessages([
                'config_json.hotspots' => ['object_exploration requires hotspots array.'],
            ]);
        }
        if (empty($config['answer']['target_ids']) || !is_array($config['answer']['target_ids'])) {
            throw ValidationException::withMessages([
                'config_json.answer.target_ids' => ['object_exploration requires answer.target_ids.'],
            ]);
        }
    }

    protected function validateMathBlocks(array $config)
    {
        if (!isset($config['expression']) || !is_array($config['expression'])) {
            throw ValidationException::withMessages([
                'config_json.expression' => ['math_blocks requires expression object.'],
            ]);
        }
        if (!isset($config['answer']['correct_value'])) {
            throw ValidationException::withMessages([
                'config_json.answer.correct_value' => ['math_blocks requires answer.correct_value.'],
            ]);
        }
    }

    protected function validateCharacterQuiz(array $config)
    {
        if (empty($config['choices']) || !is_array($config['choices'])) {
            throw ValidationException::withMessages([
                'config_json.choices' => ['character_quiz requires choices array.'],
            ]);
        }
        if (empty($config['answer']['correct_choice_id'])) {
            throw ValidationException::withMessages([
                'config_json.answer.correct_choice_id' => ['character_quiz requires answer.correct_choice_id.'],
            ]);
        }
    }

    protected function rejectUnsafePayloads(array $node, $path = 'config_json')
    {
        $forbiddenKeys = ['script', 'eval', 'function', 'onclick', 'onload', 'onerror', '__proto__'];

        foreach ($node as $key => $value) {
            $lowerKey = strtolower((string) $key);
            if (in_array($lowerKey, $forbiddenKeys, true)) {
                throw ValidationException::withMessages([
                    $path . '.' . $key => ['Unsafe executable key is not permitted in interaction config.'],
                ]);
            }

            if (is_array($value)) {
                $this->rejectUnsafePayloads($value, $path . '.' . $key);
            } elseif (is_string($value)) {
                if (preg_match('/<\s*script|javascript\s*:/i', $value)) {
                    throw ValidationException::withMessages([
                        $path . '.' . $key => ['Executable script content is not permitted in interaction config.'],
                    ]);
                }
            }
        }
    }
}
