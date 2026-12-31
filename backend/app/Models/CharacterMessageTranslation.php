<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class CharacterMessageTranslation extends Model
{
    protected $fillable = [
        'character_id',
        'event_key',
        'language_code',
        'message_text',
        'audio_path',
        'audio_checksum',
    ];

    public function character()
    {
        return $this->belongsTo(Character::class, 'character_id');
    }
}
