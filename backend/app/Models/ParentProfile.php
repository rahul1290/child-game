<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ParentProfile extends Model
{
    protected $fillable = [
        'user_id',
        'display_name',
        'preferred_language',
        'pin_hash',
        'consent_accepted_at',
    ];

    protected $hidden = [
        'pin_hash',
    ];

    protected $casts = [
        'consent_accepted_at' => 'datetime',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function students()
    {
        return $this->hasMany(StudentProfile::class, 'parent_profile_id');
    }
}
