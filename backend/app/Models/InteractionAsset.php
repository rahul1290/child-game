<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class InteractionAsset extends Model
{
    protected $fillable = [
        'question_interaction_id',
        'asset_key',
        'category',
        'name_en',
        'name_hi',
        'media_id',
        'file_path',
        'mime_type',
        'checksum_sha256',
        'asset_version',
        'metadata',
    ];

    protected $casts = [
        'asset_version' => 'integer',
        'metadata' => 'array',
    ];

    public function media()
    {
        return $this->belongsTo(QuestionMedia::class, 'media_id');
    }
}
