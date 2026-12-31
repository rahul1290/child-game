<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ReleaseAsset extends Model
{
    protected $fillable = [
        'app_release_id',
        'asset_type',
        'asset_key',
        'file_path',
        'checksum_sha256',
        'file_size_bytes',
        'asset_version',
    ];

    protected $casts = [
        'file_size_bytes' => 'integer',
        'asset_version' => 'integer',
    ];

    public function release()
    {
        return $this->belongsTo(AppRelease::class, 'app_release_id');
    }
}
