<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Character extends Model
{
    protected $fillable = [
        'slug',
        'name_en',
        'name_hi',
        'description_en',
        'description_hi',
        'default_avatar_path',
        'is_active',
    ];

    protected $casts = [
        'is_active' => 'boolean',
    ];

    public function animations()
    {
        return $this->hasMany(CharacterAnimation::class, 'character_id');
    }

    public function messages()
    {
        return $this->hasMany(CharacterMessageTranslation::class, 'character_id');
    }
}
