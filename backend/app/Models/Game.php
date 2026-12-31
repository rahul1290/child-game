<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Game extends Model
{
    protected $fillable = [
        'slug',
        'name_en',
        'name_hi',
        'description_en',
        'description_hi',
        'game_engine_type',
        'config_json',
        'icon_key',
        'is_active',
        'sort_order',
    ];

    protected $casts = [
        'config_json' => 'array',
        'is_active' => 'boolean',
        'sort_order' => 'integer',
    ];

    public function sessions()
    {
        return $this->hasMany(GameSession::class, 'game_id');
    }
}
