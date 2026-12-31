<?php

namespace App\Http\Requests\Academic;

use Illuminate\Foundation\Http\FormRequest;

class SubjectRequest extends FormRequest
{
    public function authorize()
    {
        return $this->user() && $this->user()->isAdmin();
    }

    public function rules()
    {
        $subjectId = $this->route('subject') ? $this->route('subject')->id : null;

        return [
            'code' => 'required|string|max:50|unique:subjects,code,' . $subjectId,
            'name_en' => 'required|string|max:120',
            'name_hi' => 'required|string|max:120',
            'description_en' => 'nullable|string|max:255',
            'description_hi' => 'nullable|string|max:255',
            'icon_key' => 'nullable|string|max:60',
            'color_hex' => 'nullable|string|max:20',
            'sort_order' => 'nullable|integer|min:0',
            'is_active' => 'nullable|boolean',
        ];
    }
}
