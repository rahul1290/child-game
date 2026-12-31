<?php

namespace App\Http\Requests\Auth;

use Illuminate\Foundation\Http\FormRequest;

class LoginRequest extends FormRequest
{
    public function authorize()
    {
        return true;
    }

    public function rules()
    {
        return [
            'email' => 'required_without:username|nullable|string|max:160',
            'username' => 'required_without:email|nullable|string|max:80',
            'password' => 'required|string|min:6',
            'device_name' => 'nullable|string|max:100',
        ];
    }
}
