<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class QuestionMatch extends Model
{
    protected $fillable = [
        'question_id',
        'pair_key',
        'sort_order',
        'left_media_id',
        'right_media_id',
    ];

    protected $casts = [
        'sort_order' => 'integer',
    ];

    public function question()
    {
        return $this->belongsTo(Question::class, 'question_id');
    }

    public function translations()
    {
        return $this->hasMany(QuestionMatchTranslation::class, 'question_match_id');
    }

    public function leftMedia()
    {
        return $this->belongsTo(QuestionMedia::class, 'left_media_id');
    }

    public function rightMedia()
    {
        return $this->belongsTo(QuestionMedia::class, 'right_media_id');
    }
}
