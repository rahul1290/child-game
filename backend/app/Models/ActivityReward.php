<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ActivityReward extends Model
{
    protected $fillable = [
        'student_profile_id',
        'activity_id',
        'reward_type',
        'reward_key',
        'title_en',
        'title_hi',
        'icon_emoji',
        'earned_at',
    ];

    protected $casts = [
        'earned_at' => 'datetime',
    ];
}
