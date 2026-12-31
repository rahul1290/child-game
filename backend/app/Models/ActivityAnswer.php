<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ActivityAnswer extends Model
{
    protected $fillable = [
        'activity_id',
        'answer_type',
        'answer_json',
    ];

    protected $casts = [
        'answer_json' => 'array',
    ];

    public function activity()
    {
        return $this->belongsTo(Activity::class, 'activity_id');
    }
}
