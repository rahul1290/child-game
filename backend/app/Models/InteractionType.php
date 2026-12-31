<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class InteractionType extends Model
{
    protected $fillable = [
        'slug',
        'name_en',
        'name_hi',
        'description',
        'current_schema_version',
        'min_renderer_version',
        'json_schema',
        'is_active',
    ];

    protected $casts = [
        'current_schema_version' => 'integer',
        'min_renderer_version' => 'integer',
        'json_schema' => 'array',
        'is_active' => 'boolean',
    ];

    public function templates()
    {
        return $this->hasMany(InteractionTemplate::class, 'interaction_type_id');
    }

    public function components()
    {
        return $this->belongsToMany(EditorComponent::class, 'interaction_type_components', 'interaction_type_id', 'editor_component_id')
            ->withPivot(['is_required', 'max_instances'])
            ->withTimestamps();
    }
}
