<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class QuestionOption extends Model
{
    protected $fillable = [
        'question_id',
        'option_key',
        'sort_order',
        'is_correct',
        'media_id',
    ];

    protected $casts = [
        'sort_order' => 'integer',
        'is_correct' => 'boolean',
    ];

    public function question()
    {
        return $this->belongsTo(Question::class, 'question_id');
    }

    public function translations()
    {
        return $this->hasMany(QuestionOptionTranslation::class, 'question_option_id');
    }

    public function media()
    {
        return $this->belongsTo(QuestionMedia::class, 'media_id');
    }
}
