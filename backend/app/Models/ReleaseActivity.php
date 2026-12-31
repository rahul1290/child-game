<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ReleaseActivity extends Model
{
    protected $fillable = [
        'app_release_id',
        'activity_id',
        'activity_version_id',
        'age_group',
        'change_type',
        'is_deleted_tombstone',
        'payload_checksum',
    ];

    protected $casts = [
        'is_deleted_tombstone' => 'boolean',
    ];

    public function release()
    {
        return $this->belongsTo(AppRelease::class, 'app_release_id');
    }

    public function activityVersion()
    {
        return $this->belongsTo(ActivityVersion::class, 'activity_version_id');
    }
}
