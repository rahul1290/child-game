<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class StudentProfile extends Model
{
    protected $fillable = [
        'user_id',
        'parent_profile_id',
        'class_id',
        'display_name',
        'avatar_key',
        'preferred_language',
        'stars_total',
        'xp_total',
        'streak_days',
        'last_active_at',
    ];

    protected $casts = [
        'id' => 'integer',
        'user_id' => 'integer',
        'parent_profile_id' => 'integer',
        'class_id' => 'integer',
        'stars_total' => 'integer',
        'xp_total' => 'integer',
        'streak_days' => 'integer',
        'last_active_at' => 'datetime',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function parentProfile()
    {
        return $this->belongsTo(ParentProfile::class, 'parent_profile_id');
    }

    public function schoolClass()
    {
        return $this->belongsTo(SchoolClass::class, 'class_id');
    }

    public function gameSessions()
    {
        return $this->hasMany(GameSession::class, 'student_profile_id');
    }

    public function progress()
    {
        return $this->hasMany(StudentProgress::class, 'student_profile_id');
    }

    public function rewards()
    {
        return $this->hasMany(StudentReward::class, 'student_profile_id');
    }

    public function syncLogs()
    {
        return $this->hasMany(StudentSyncLog::class, 'student_profile_id');
    }
}
