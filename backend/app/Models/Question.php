<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Question extends Model
{
    use SoftDeletes;

    const TYPE_MCQ = 'mcq';
    const TYPE_TRUE_FALSE = 'true_false';
    const TYPE_FILL_BLANK = 'fill_blank';
    const TYPE_MATCHING = 'matching';
    const TYPE_INTERACTIVE = 'interactive';

    const DIFFICULTY_EASY = 'easy';
    const DIFFICULTY_MEDIUM = 'medium';
    const DIFFICULTY_HARD = 'hard';

    const STATUS_DRAFT = 'draft';
    const STATUS_PENDING = 'pending';
    const STATUS_APPROVED = 'approved';
    const STATUS_PUBLISHED = 'published';
    const STATUS_REJECTED = 'rejected';
    const STATUS_CHANGES_REQUESTED = 'changes_requested';
    const STATUS_ARCHIVED = 'archived';

    protected $fillable = [
        'uuid',
        'class_id',
        'subject_id',
        'topic_id',
        'created_by',
        'question_type',
        'difficulty',
        'status',
        'current_version',
        'published_version_id',
        'canonical_answer',
        'points',
        'estimated_seconds',
        'is_interactive',
    ];

    protected $casts = [
        'id' => 'integer',
        'class_id' => 'integer',
        'subject_id' => 'integer',
        'topic_id' => 'integer',
        'created_by' => 'integer',
        'current_version' => 'integer',
        'published_version_id' => 'integer',
        'canonical_answer' => 'array',
        'points' => 'integer',
        'estimated_seconds' => 'integer',
        'is_interactive' => 'boolean',
    ];

    public function schoolClass()
    {
        return $this->belongsTo(SchoolClass::class, 'class_id');
    }

    public function subject()
    {
        return $this->belongsTo(Subject::class, 'subject_id');
    }

    public function topic()
    {
        return $this->belongsTo(Topic::class, 'topic_id');
    }

    public function creator()
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function translations()
    {
        return $this->hasMany(QuestionTranslation::class, 'question_id');
    }

    public function options()
    {
        return $this->hasMany(QuestionOption::class, 'question_id')->orderBy('sort_order');
    }

    public function matches()
    {
        return $this->hasMany(QuestionMatch::class, 'question_id')->orderBy('sort_order');
    }

    public function blanks()
    {
        return $this->hasMany(QuestionBlank::class, 'question_id')->orderBy('blank_index');
    }

    public function media()
    {
        return $this->hasMany(QuestionMedia::class, 'question_id');
    }

    public function reviews()
    {
        return $this->hasMany(QuestionReview::class, 'question_id')->orderByDesc('created_at');
    }

    public function versions()
    {
        return $this->hasMany(QuestionVersion::class, 'question_id')->orderByDesc('version_number');
    }

    public function publishedVersion()
    {
        return $this->belongsTo(QuestionVersion::class, 'published_version_id');
    }

    public function interactions()
    {
        return $this->hasMany(QuestionInteraction::class, 'question_id');
    }

    public function primaryInteraction()
    {
        return $this->hasOne(QuestionInteraction::class, 'question_id')->where('is_primary', true);
    }

    public function characterSetting()
    {
        return $this->hasOne(QuestionCharacterSetting::class, 'question_id');
    }

    public function editorDrafts()
    {
        return $this->hasMany(QuestionEditorDraft::class, 'question_id');
    }
}
