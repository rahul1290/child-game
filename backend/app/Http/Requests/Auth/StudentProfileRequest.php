<?php

namespace App\Http\Requests\Auth;

use Illuminate\Foundation\Http\FormRequest;

class StudentProfileRequest extends FormRequest
{
    public function authorize()
    {
        return $this->user() && $this->user()->hasAnyRole(['parent', 'admin']);
    }

    public function rules()
    {
        return [
            'display_name' => 'required|string|min:2|max:80',
            'class_id' => 'required|integer|exists:classes,id',
            'avatar_key' => 'nullable|string|max:60',
            'preferred_language' => 'nullable|in:en,hi',
        ];
    }
}
