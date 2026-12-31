<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class QuestionCharacterSetting extends Model
{
    protected $fillable = [
        'question_id',
        'character_id',
        'intro_state',
        'success_state',
        'failure_state',
        'custom_intro_en',
        'custom_intro_hi',
        'show_character',
    ];

    protected $casts = [
        'show_character' => 'boolean',
    ];

    public function question()
    {
        return $this->belongsTo(Question::class, 'question_id');
    }

    public function character()
    {
        return $this->belongsTo(Character::class, 'character_id');
    }
}
