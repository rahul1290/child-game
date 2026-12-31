<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class StudentReward extends Model
{
    protected $fillable = [
        'student_profile_id',
        'reward_key',
        'title_en',
        'title_hi',
        'stars_cost',
        'badge_icon',
        'earned_at',
        'metadata',
    ];

    protected $casts = [
        'stars_cost' => 'integer',
        'earned_at' => 'datetime',
        'metadata' => 'array',
    ];
}
