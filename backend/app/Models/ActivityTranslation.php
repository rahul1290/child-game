<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ActivityTranslation extends Model
{
    protected $fillable = [
        'activity_id',
        'language_code',
        'title',
        'instruction_text',
        'hint_text',
        'positive_feedback',
        'audio_path',
    ];

    public function activity()
    {
        return $this->belongsTo(Activity::class, 'activity_id');
    }
}
