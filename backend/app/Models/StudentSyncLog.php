<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class StudentSyncLog extends Model
{
    protected $fillable = [
        'student_profile_id',
        'app_release_id',
        'last_acknowledged_version',
        'class_id',
        'language_code',
        'sync_status',
        'device_identifier',
        'error_message',
        'synced_at',
    ];

    protected $casts = [
        'last_acknowledged_version' => 'integer',
        'class_id' => 'integer',
        'synced_at' => 'datetime',
    ];
}
