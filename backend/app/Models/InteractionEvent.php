<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class InteractionEvent extends Model
{
    protected $fillable = [
        'question_interaction_id',
        'event_name',
        'trigger_type',
        'action_type',
        'event_config',
    ];

    protected $casts = [
        'event_config' => 'array',
    ];
}
