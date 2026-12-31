<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ActivityEditorDraft extends Model
{
    protected $fillable = [
        'activity_id',
        'user_id',
        'learning_world_id',
        'activity_type_id',
        'age_group',
        'draft_payload',
    ];

    protected $casts = [
        'draft_payload' => 'array',
    ];

    public function activity()
    {
        return $this->belongsTo(Activity::class, 'activity_id');
    }
}
