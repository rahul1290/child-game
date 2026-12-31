<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class StudentProgress extends Model
{
    protected $table = 'student_progress';

    protected $fillable = [
        'student_profile_id',
        'class_id',
        'subject_id',
        'topic_id',
        'questions_attempted',
        'questions_correct',
        'total_stars',
        'mastery_percent',
        'last_played_at',
    ];

    protected $casts = [
        'questions_attempted' => 'integer',
        'questions_correct' => 'integer',
        'total_stars' => 'integer',
        'mastery_percent' => 'float',
        'last_played_at' => 'datetime',
    ];

    public function studentProfile()
    {
        return $this->belongsTo(StudentProfile::class, 'student_profile_id');
    }

    public function subject()
    {
        return $this->belongsTo(Subject::class, 'subject_id');
    }
}
