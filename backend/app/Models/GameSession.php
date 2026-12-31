<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class GameSession extends Model
{
    protected $fillable = [
        'session_uuid',
        'student_profile_id',
        'game_id',
        'class_id',
        'subject_id',
        'language_code',
        'mode',
        'total_questions',
        'correct_count',
        'score',
        'stars_earned',
        'started_at',
        'completed_at',
        'synced_at',
    ];

    protected $casts = [
        'total_questions' => 'integer',
        'correct_count' => 'integer',
        'score' => 'integer',
        'stars_earned' => 'integer',
        'started_at' => 'datetime',
        'completed_at' => 'datetime',
        'synced_at' => 'datetime',
    ];

    public function studentProfile()
    {
        return $this->belongsTo(StudentProfile::class, 'student_profile_id');
    }

    public function game()
    {
        return $this->belongsTo(Game::class, 'game_id');
    }

    public function answers()
    {
        return $this->hasMany(GameSessionAnswer::class, 'game_session_id');
    }
}
