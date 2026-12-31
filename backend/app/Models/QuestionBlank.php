<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class QuestionBlank extends Model
{
    protected $fillable = [
        'question_id',
        'blank_key',
        'blank_index',
        'case_sensitive',
    ];

    protected $casts = [
        'blank_index' => 'integer',
        'case_sensitive' => 'boolean',
    ];

    public function question()
    {
        return $this->belongsTo(Question::class, 'question_id');
    }

    public function answers()
    {
        return $this->hasMany(QuestionBlankAnswer::class, 'question_blank_id');
    }
}
