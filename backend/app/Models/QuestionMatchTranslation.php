<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class QuestionMatchTranslation extends Model
{
    protected $fillable = [
        'question_match_id',
        'language_code',
        'left_text',
        'right_text',
    ];

    public function match()
    {
        return $this->belongsTo(QuestionMatch::class, 'question_match_id');
    }
}
