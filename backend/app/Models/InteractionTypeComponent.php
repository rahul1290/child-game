<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class InteractionTypeComponent extends Model
{
    protected $fillable = [
        'interaction_type_id',
        'editor_component_id',
        'is_required',
        'max_instances',
    ];

    protected $casts = [
        'is_required' => 'boolean',
        'max_instances' => 'integer',
    ];
}
