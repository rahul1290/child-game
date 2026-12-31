<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class QuestionVersion extends Model
{
    protected $fillable = [
        'question_id',
        'version_number',
        'status',
        'snapshot_payload',
        'created_by',
        'approved_by',
        'published_at',
        'is_locked',
    ];

    protected $casts = [
        'version_number' => 'integer',
        'snapshot_payload' => 'array',
        'published_at' => 'datetime',
        'is_locked' => 'boolean',
    ];

    public function question()
    {
        return $this->belongsTo(Question::class, 'question_id');
    }

    public function creator()
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function approver()
    {
        return $this->belongsTo(User::class, 'approved_by');
    }
}
