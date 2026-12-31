<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ActivityTemplate extends Model
{
    protected $fillable = [
        'activity_type_id',
        'slug',
        'name_en',
        'name_hi',
        'age_group',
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

    public function activityType()
    {
        return $this->belongsTo(ActivityType::class, 'activity_type_id');
    }
}
