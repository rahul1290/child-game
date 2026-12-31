<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ActivityVersion extends Model
{
    protected $fillable = [
        'activity_id',
        'version_number',
        'snapshot_json',
        'checksum_sha256',
        'is_published',
        'created_by',
        'published_at',
    ];

    protected $casts = [
        'version_number' => 'integer',
        'snapshot_json' => 'array',
        'is_published' => 'boolean',
        'published_at' => 'datetime',
    ];

    public function activity()
    {
        return $this->belongsTo(Activity::class, 'activity_id');
    }
}
