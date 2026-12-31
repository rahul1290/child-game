<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class QuestionBlankAnswer extends Model
{
    protected $fillable = [
        'question_blank_id',
        'accepted_answer',
        'is_primary',
        'language_code',
    ];

    protected $casts = [
        'is_primary' => 'boolean',
    ];

    public function blank()
    {
        return $this->belongsTo(QuestionBlank::class, 'question_blank_id');
    }
}
