<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ActivityAsset extends Model
{
    protected $fillable = [
        'activity_id',
        'asset_key',
        'asset_type',
        'name_en',
        'name_hi',
        'media_id',
        'file_path',
        'svg_content',
        'checksum_sha256',
        'asset_version',
        'metadata',
    ];

    protected $casts = [
        'asset_version' => 'integer',
        'metadata' => 'array',
    ];

    public function activity()
    {
        return $this->belongsTo(Activity::class, 'activity_id');
    }

    public function media()
    {
        return $this->belongsTo(QuestionMedia::class, 'media_id');
    }
}
