<?php

namespace App\Http\Requests\Academic;

use Illuminate\Foundation\Http\FormRequest;

class ClassRequest extends FormRequest
{
    public function authorize()
    {
        return $this->user() && $this->user()->isAdmin();
    }

    public function rules()
    {
        $classId = $this->route('schoolClass') ? $this->route('schoolClass')->id : null;

        return [
            'grade_number' => 'required|integer|min:1|max:12|unique:classes,grade_number,' . $classId,
            'code' => 'required|string|max:30|unique:classes,code,' . $classId,
            'name_en' => 'required|string|max:100',
            'name_hi' => 'required|string|max:100',
            'description_en' => 'nullable|string|max:255',
            'description_hi' => 'nullable|string|max:255',
            'sort_order' => 'nullable|integer|min:0',
            'is_active' => 'nullable|boolean',
        ];
    }
}
