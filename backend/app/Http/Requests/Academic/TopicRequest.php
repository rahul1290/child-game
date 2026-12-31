<?php

namespace App\Http\Requests\Academic;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class TopicRequest extends FormRequest
{
    public function authorize()
    {
        return $this->user() && $this->user()->isAdmin();
    }

    public function rules()
    {
        $topicId = $this->route('topic') ? $this->route('topic')->id : null;
        $classId = $this->input('class_id');
        $subjectId = $this->input('subject_id');

        return [
            'class_id' => 'required|integer|exists:classes,id',
            'subject_id' => 'required|integer|exists:subjects,id',
            'code' => [
                'required',
                'string',
                'max:80',
                Rule::unique('topics', 'code')
                    ->where(function ($query) use ($classId, $subjectId) {
                        return $query->where('class_id', $classId)->where('subject_id', $subjectId);
                    })
                    ->ignore($topicId),
            ],
            'name_en' => 'required|string|max:150',
            'name_hi' => 'required|string|max:150',
            'description_en' => 'nullable|string|max:255',
            'description_hi' => 'nullable|string|max:255',
            'sort_order' => 'nullable|integer|min:0',
            'is_active' => 'nullable|boolean',
        ];
    }
}
