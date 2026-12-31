<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ActivityProgress extends Model
{
    protected $table = 'activity_progress';

    protected $fillable = [
        'student_profile_id',
        'learning_world_id',
        'activity_id',
        'age_group',
        'completions_count',
        'stars_earned',
        'last_played_at',
        'completed_payload_json',
    ];

    protected $casts = [
        'completions_count' => 'integer',
        'stars_earned' => 'integer',
        'last_played_at' => 'datetime',
        'completed_payload_json' => 'array',
    ];
}
