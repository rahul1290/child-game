<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class CharacterAnimation extends Model
{
    protected $fillable = [
        'character_id',
        'state_key',
        'format',
        'file_path',
        'state_machine_name',
        'artboard_name',
        'duration_ms',
        'checksum_sha256',
        'asset_version',
        'is_published',
    ];

    protected $casts = [
        'duration_ms' => 'integer',
        'asset_version' => 'integer',
        'is_published' => 'boolean',
    ];

    public function character()
    {
        return $this->belongsTo(Character::class, 'character_id');
    }
}
