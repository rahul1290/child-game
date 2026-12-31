<?php

namespace App\Services;

use App\Models\Question;

class QuestionEvaluationService
{
    /**
     * Evaluate a student/preview submitted answer against canonical question truth.
     *
     * @param Question $question
     * @param array $submittedAnswer
     * @return array
     */
    public function evaluate(Question $question, array $submittedAnswer)
    {
        $question->loadMissing([
            'options',
            'matches',
            'blanks.answers',
            'primaryInteraction.interactionType',
        ]);

        $isCorrect = false;

        switch ($question->question_type) {
            case Question::TYPE_MCQ:
                $selectedKey = $submittedAnswer['selected_option_key'] ?? null;
                $correctOption = $question->options->firstWhere('is_correct', true);
                $isCorrect = $correctOption && $selectedKey !== null && (string) $correctOption->option_key === (string) $selectedKey;
                break;

            case Question::TYPE_TRUE_FALSE:
                $expected = isset($question->canonical_answer['correct_value'])
                    ? (bool) $question->canonical_answer['correct_value']
                    : null;
                $actual = array_key_exists('selected_value', $submittedAnswer)
                    ? filter_var($submittedAnswer['selected_value'], FILTER_VALIDATE_BOOLEAN, FILTER_NULL_ON_FAILURE)
                    : null;
                $isCorrect = $expected !== null && $actual !== null && $expected === $actual;
                break;

            case Question::TYPE_FILL_BLANK:
                $isCorrect = $this->evaluateFillBlanks($question, $submittedAnswer);
                break;

            case Question::TYPE_MATCHING:
                $isCorrect = $this->evaluateMatching($question, $submittedAnswer);
                break;

            case Question::TYPE_INTERACTIVE:
                $isCorrect = $this->evaluateInteractive($question, $submittedAnswer);
                break;
        }

        $pointsAwarded = $isCorrect ? (int) $question->points : 0;

        return [
            'is_correct' => $isCorrect,
            'points_awarded' => $pointsAwarded,
        ];
    }

    protected function evaluateFillBlanks(Question $question, array $submittedAnswer)
    {
        $answersMap = $submittedAnswer['blanks'] ?? [];
        if ($question->blanks->isEmpty() || !is_array($answersMap)) {
            return false;
        }

        foreach ($question->blanks as $blank) {
            $given = isset($answersMap[$blank->blank_key]) ? trim((string) $answersMap[$blank->blank_key]) : '';
            if ($given === '') {
                return false;
            }

            $matched = false;
            foreach ($blank->answers as $accepted) {
                $expected = trim((string) $accepted->accepted_answer);
                if ($blank->case_sensitive) {
                    if ($given === $expected) {
                        $matched = true;
                        break;
                    }
                } else {
                    if (mb_strtolower($given, 'UTF-8') === mb_strtolower($expected, 'UTF-8')) {
                        $matched = true;
                        break;
                    }
                }
            }

            if (!$matched) {
                return false;
            }
        }

        return true;
    }

    protected function evaluateMatching(Question $question, array $submittedAnswer)
    {
        $pairs = $submittedAnswer['pairs'] ?? [];
        if ($question->matches->isEmpty() || !is_array($pairs)) {
            return false;
        }

        if (count($pairs) !== $question->matches->count()) {
            return false;
        }

        foreach ($question->matches as $match) {
            if (!isset($pairs[$match->pair_key]) || (string) $pairs[$match->pair_key] !== (string) $match->pair_key) {
                return false;
            }
        }

        return true;
    }

    protected function evaluateInteractive(Question $question, array $submittedAnswer)
    {
        $interaction = $question->primaryInteraction;
        if (!$interaction || !$interaction->interactionType) {
            return false;
        }

        $type = $interaction->interactionType->slug;
        $answerConfig = $interaction->config_json['answer'] ?? [];

        switch ($type) {
            case 'object_counting':
            case 'math_blocks':
                return isset($submittedAnswer['value'])
                    && isset($answerConfig['correct_value'])
                    && (string) $submittedAnswer['value'] === (string) $answerConfig['correct_value'];

            case 'drag_drop':
                $expected = $answerConfig['mappings'] ?? [];
                $given = $submittedAnswer['mappings'] ?? [];
                return is_array($given) && !empty($expected) && $this->assocArraysEqual($expected, $given);

            case 'sequence_puzzle':
                $expected = $answerConfig['correct_order'] ?? [];
                $given = $submittedAnswer['order'] ?? [];
                return is_array($given) && array_values($expected) === array_values($given);

            case 'interactive_matching':
                $expected = $answerConfig['pairs'] ?? [];
                $given = $submittedAnswer['pairs'] ?? [];
                return is_array($given) && !empty($expected) && $this->assocArraysEqual($expected, $given);

            case 'object_exploration':
                $expected = $answerConfig['target_ids'] ?? [];
                $given = $submittedAnswer['selected_ids'] ?? [];
                if (!is_array($given) || empty($expected)) {
                    return false;
                }
                sort($expected);
                sort($given);
                return array_values($expected) === array_values($given);

            case 'character_quiz':
                return isset($submittedAnswer['selected_choice_id'])
                    && isset($answerConfig['correct_choice_id'])
                    && (string) $submittedAnswer['selected_choice_id'] === (string) $answerConfig['correct_choice_id'];
        }

        return false;
    }

    protected function assocArraysEqual(array $expected, array $given)
    {
        if (count($expected) !== count($given)) {
            return false;
        }

        foreach ($expected as $key => $val) {
            if (!array_key_exists($key, $given) || (string) $given[$key] !== (string) $val) {
                return false;
            }
        }

        return true;
    }
}
