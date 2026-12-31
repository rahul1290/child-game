<?php

namespace App\Http\Requests\Auth;

use Illuminate\Foundation\Http\FormRequest;

class ParentRegisterRequest extends FormRequest
{
    public function authorize()
    {
        return true;
    }

    public function rules()
    {
        return [
            'name' => 'required|string|min:2|max:120',
            'email' => 'required|email|max:160|unique:users,email',
            'password' => 'required|string|min:8|confirmed',
            'preferred_language' => 'nullable|in:en,hi',
            'parent_pin' => 'nullable|digits:4',
            'consent_accepted' => 'required|accepted',
            'device_name' => 'nullable|string|max:100',
        ];
    }
}
