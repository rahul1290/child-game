<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class InteractionTemplate extends Model
{
    protected $fillable = [
        'interaction_type_id',
        'slug',
        'name_en',
        'name_hi',
        'thumbnail_url',
        'schema_version',
        'default_config',
        'is_active',
    ];

    protected $casts = [
        'schema_version' => 'integer',
        'default_config' => 'array',
        'is_active' => 'boolean',
    ];

    public function interactionType()
    {
        return $this->belongsTo(InteractionType::class, 'interaction_type_id');
    }
}
