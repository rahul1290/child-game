<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class EditorComponent extends Model
{
    protected $fillable = [
        'component_key',
        'category',
        'label_en',
        'label_hi',
        'icon_name',
        'default_props',
        'prop_schema',
        'is_active',
        'sort_order',
    ];

    protected $casts = [
        'default_props' => 'array',
        'prop_schema' => 'array',
        'is_active' => 'boolean',
        'sort_order' => 'integer',
    ];
}
