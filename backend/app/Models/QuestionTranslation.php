<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class QuestionTranslation extends Model
{
    protected $fillable = [
        'question_id',
        'language_code',
        'question_text',
        'explanation_text',
        'hint_text',
        'audio_media_id',
    ];

    public function question()
    {
        return $this->belongsTo(Question::class, 'question_id');
    }

    public function audioMedia()
    {
        return $this->belongsTo(QuestionMedia::class, 'audio_media_id');
    }
}
