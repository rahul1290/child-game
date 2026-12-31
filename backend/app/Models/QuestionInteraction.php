<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class QuestionInteraction extends Model
{
    protected $fillable = [
        'question_id',
        'interaction_type_id',
        'interaction_template_id',
        'schema_version',
        'renderer_version',
        'config_json',
        'is_primary',
    ];

    protected $casts = [
        'schema_version' => 'integer',
        'renderer_version' => 'integer',
        'config_json' => 'array',
        'is_primary' => 'boolean',
    ];

    public function question()
    {
        return $this->belongsTo(Question::class, 'question_id');
    }

    public function interactionType()
    {
        return $this->belongsTo(InteractionType::class, 'interaction_type_id');
    }

    public function template()
    {
        return $this->belongsTo(InteractionTemplate::class, 'interaction_template_id');
    }

    public function steps()
    {
        return $this->hasMany(InteractionStep::class, 'question_interaction_id')->orderBy('step_order');
    }

    public function assets()
    {
        return $this->hasMany(InteractionAsset::class, 'question_interaction_id');
    }

    public function events()
    {
        return $this->hasMany(InteractionEvent::class, 'question_interaction_id');
    }
}
