<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ActivitySession extends Model
{
    protected $fillable = [
        'session_uuid',
        'student_profile_id',
        'learning_world_id',
        'activity_id',
        'age_group',
        'language_code',
        'completed',
        'attempts_count',
        'stars_earned',
        'duration_ms',
        'completed_at',
    ];

    protected $casts = [
        'completed' => 'boolean',
        'attempts_count' => 'integer',
        'stars_earned' => 'integer',
        'duration_ms' => 'integer',
        'completed_at' => 'datetime',
    ];

    public function studentProfile()
    {
        return $this->belongsTo(StudentProfile::class, 'student_profile_id');
    }

    public function activity()
    {
        return $this->belongsTo(Activity::class, 'activity_id');
    }
}
