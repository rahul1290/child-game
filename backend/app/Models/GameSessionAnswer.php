<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class GameSessionAnswer extends Model
{
    protected $fillable = [
        'game_session_id',
        'question_id',
        'question_version_id',
        'submitted_answer',
        'is_correct',
        'points_awarded',
        'time_spent_ms',
        'hints_used',
        'answered_at',
    ];

    protected $casts = [
        'submitted_answer' => 'array',
        'is_correct' => 'boolean',
        'points_awarded' => 'integer',
        'time_spent_ms' => 'integer',
        'hints_used' => 'integer',
        'answered_at' => 'datetime',
    ];

    public function session()
    {
        return $this->belongsTo(GameSession::class, 'game_session_id');
    }

    public function question()
    {
        return $this->belongsTo(Question::class, 'question_id');
    }
}
