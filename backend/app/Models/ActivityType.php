<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ActivityType extends Model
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
        return $this->hasMany(ActivityTemplate::class, 'activity_type_id');
    }

    public function activities()
    {
        return $this->hasMany(Activity::class, 'activity_type_id');
    }
}
