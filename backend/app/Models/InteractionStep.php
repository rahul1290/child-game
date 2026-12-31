<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class InteractionStep extends Model
{
    protected $fillable = [
        'question_interaction_id',
        'step_order',
        'step_key',
        'instruction_en',
        'instruction_hi',
        'step_config',
    ];

    protected $casts = [
        'step_order' => 'integer',
        'step_config' => 'array',
    ];

    public function questionInteraction()
    {
        return $this->belongsTo(QuestionInteraction::class, 'question_interaction_id');
    }
}
