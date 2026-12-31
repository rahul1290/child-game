<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ActivityReview extends Model
{
    protected $fillable = [
        'activity_id',
        'reviewer_id',
        'decision',
        'comments',
        'reviewed_version',
    ];

    protected $casts = [
        'reviewed_version' => 'integer',
    ];

    public function activity()
    {
        return $this->belongsTo(Activity::class, 'activity_id');
    }

    public function reviewer()
    {
        return $this->belongsTo(User::class, 'reviewer_id');
    }
}
