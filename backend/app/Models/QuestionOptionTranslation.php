<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class QuestionOptionTranslation extends Model
{
    protected $fillable = [
        'question_option_id',
        'language_code',
        'option_text',
    ];

    public function option()
    {
        return $this->belongsTo(QuestionOption::class, 'question_option_id');
    }
}
