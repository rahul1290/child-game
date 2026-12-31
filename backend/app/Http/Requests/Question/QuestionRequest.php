<?php

namespace App\Http\Requests\Question;

use App\Models\Question;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Validator;

class QuestionRequest extends FormRequest
{
    public function authorize()
    {
        return $this->user() && $this->user()->hasAnyRole(['admin', 'teacher']);
    }

    public function rules()
    {
        $isUpdate = $this->isMethod('PUT') || $this->isMethod('PATCH');
        $req = $isUpdate ? 'sometimes' : 'required';

        return [
            'class_id' => $req . '|integer|exists:classes,id',
            'subject_id' => $req . '|integer|exists:subjects,id',
            'topic_id' => 'nullable|integer|exists:topics,id',
            'question_type' => $req . '|in:mcq,true_false,fill_blank,matching,interactive',
            'difficulty' => 'nullable|in:easy,medium,hard',
            'points' => 'nullable|integer|min:1|max:500',
            'estimated_seconds' => 'nullable|integer|min:5|max:600',
            'canonical_answer' => 'nullable|array',
            'correct_boolean' => 'nullable|boolean',

            'translations' => $req . '|array',
            'translations.en' => $req . '|array',
            'translations.en.question_text' => $req . '|string|min:2',
            'translations.en.explanation_text' => 'nullable|string',
            'translations.en.hint_text' => 'nullable|string',
            'translations.en.audio_media_id' => 'nullable|integer|exists:question_media,id',

            'translations.hi' => $req . '|array',
            'translations.hi.question_text' => $req . '|string|min:2',
            'translations.hi.explanation_text' => 'nullable|string',
            'translations.hi.hint_text' => 'nullable|string',
            'translations.hi.audio_media_id' => 'nullable|integer|exists:question_media,id',

            'options' => 'required_if:question_type,mcq|array|min:2|max:6',
            'options.*.option_key' => 'nullable|string|max:30',
            'options.*.sort_order' => 'nullable|integer|min:0',
            'options.*.is_correct' => 'required_with:options|boolean',
            'options.*.media_id' => 'nullable|integer|exists:question_media,id',
            'options.*.translations.en' => 'required_without:options.*.text_en|nullable|string',
            'options.*.translations.hi' => 'required_without:options.*.text_hi|nullable|string',
            'options.*.text_en' => 'nullable|string',
            'options.*.text_hi' => 'nullable|string',

            'matches' => 'required_if:question_type,matching|array|min:2|max:8',
            'matches.*.pair_key' => 'nullable|string|max:30',
            'matches.*.translations.en.left_text' => 'nullable|string|max:255',
            'matches.*.translations.en.right_text' => 'nullable|string|max:255',
            'matches.*.translations.hi.left_text' => 'nullable|string|max:255',
            'matches.*.translations.hi.right_text' => 'nullable|string|max:255',
            'matches.*.left_text_en' => 'nullable|string|max:255',
            'matches.*.right_text_en' => 'nullable|string|max:255',
            'matches.*.left_text_hi' => 'nullable|string|max:255',
            'matches.*.right_text_hi' => 'nullable|string|max:255',

            'blanks' => 'required_if:question_type,fill_blank|array|min:1|max:5',
            'blanks.*.blank_key' => 'nullable|string|max:30',
            'blanks.*.blank_index' => 'nullable|integer|min:1',
            'blanks.*.case_sensitive' => 'nullable|boolean',
            'blanks.*.accepted_answers' => 'required_with:blanks|array|min:1',

            'interaction' => 'nullable|array',
            'interaction.interaction_type' => 'nullable|string|max:60',
            'interaction.config_json' => 'nullable|array',

            'character_setting' => 'nullable|array',
        ];
    }

    public function withValidator(Validator $validator)
    {
        $validator->after(function (Validator $v) {
            $type = $this->input('question_type');

            if ($type === Question::TYPE_MCQ && is_array($this->input('options'))) {
                $correctCount = 0;
                foreach ($this->input('options') as $opt) {
                    if (!empty($opt['is_correct'])) {
                        $correctCount++;
                    }
                }
                if ($correctCount < 1) {
                    $v->errors()->add('options', 'MCQ questions must have at least one correct option.');
                }
            }

            if ($type === Question::TYPE_TRUE_FALSE) {
                $hasCanonical = array_key_exists('correct_boolean', $this->all())
                    || isset($this->input('canonical_answer')['correct_value']);
                if (!$this->isMethod('PUT') && !$this->isMethod('PATCH') && !$hasCanonical) {
                    $v->errors()->add('canonical_answer', 'True/False questions require canonical_answer.correct_value or correct_boolean.');
                }
            }

            if ($type === Question::TYPE_INTERACTIVE && !$this->isMethod('PUT') && !$this->isMethod('PATCH')) {
                if (empty($this->input('interaction.config_json'))) {
                    $v->errors()->add('interaction', 'Interactive questions require interaction.config_json.');
                }
            }
        });
    }
}
