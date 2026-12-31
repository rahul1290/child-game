<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ActivityConfiguration extends Model
{
    protected $fillable = [
        'activity_id',
        'activity_template_id',
        'schema_version',
        'renderer_version',
        'config_json',
        'milo_settings_json',
    ];

    protected $casts = [
        'schema_version' => 'integer',
        'renderer_version' => 'integer',
        'config_json' => 'array',
        'milo_settings_json' => 'array',
    ];

    public function activity()
    {
        return $this->belongsTo(Activity::class, 'activity_id');
    }

    public function template()
    {
        return $this->belongsTo(ActivityTemplate::class, 'activity_template_id');
    }
}
