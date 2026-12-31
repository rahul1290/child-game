<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AppRelease extends Model
{
    const STATUS_DRAFT = 'draft';
    const STATUS_PUBLISHED = 'published';
    const STATUS_ARCHIVED = 'archived';

    protected $fillable = [
        'version_number',
        'release_notes',
        'min_renderer_version',
        'manifest_checksum',
        'status',
        'published_by',
        'published_at',
    ];

    protected $casts = [
        'version_number' => 'integer',
        'min_renderer_version' => 'integer',
        'published_at' => 'datetime',
    ];

    public function releaseQuestions()
    {
        return $this->hasMany(ReleaseQuestion::class, 'app_release_id');
    }

    public function releaseAssets()
    {
        return $this->hasMany(ReleaseAsset::class, 'app_release_id');
    }

    public function publisher()
    {
        return $this->belongsTo(User::class, 'published_by');
    }
}
