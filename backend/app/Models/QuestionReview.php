<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class QuestionReview extends Model
{
    protected $fillable = [
        'question_id',
        'question_version_id',
        'submitted_by',
        'reviewed_by',
        'action',
        'comments',
        'reviewed_at',
    ];

    protected $casts = [
        'reviewed_at' => 'datetime',
    ];

    public function question()
    {
        return $this->belongsTo(Question::class, 'question_id');
    }

    public function questionVersion()
    {
        return $this->belongsTo(QuestionVersion::class, 'question_version_id');
    }

    public function submitter()
    {
        return $this->belongsTo(User::class, 'submitted_by');
    }

    public function reviewer()
    {
        return $this->belongsTo(User::class, 'reviewed_by');
    }
}
