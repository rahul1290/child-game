<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Activity extends Model
{
    use SoftDeletes;

    const STATUS_DRAFT = 'draft';
    const STATUS_PENDING = 'pending';
    const STATUS_APPROVED = 'approved';
    const STATUS_PUBLISHED = 'published';
    const STATUS_REJECTED = 'rejected';
    const STATUS_CHANGES_REQUESTED = 'changes_requested';
    const STATUS_ARCHIVED = 'archived';

    protected $fillable = [
        'uuid',
        'learning_world_id',
        'activity_type_id',
        'class_id',
        'age_group',
        'difficulty',
        'status',
        'character_id',
        'stars_reward',
        'sticker_key',
        'current_version',
        'sort_order',
        'created_by',
        'updated_by',
        'approved_by',
        'published_at',
    ];

    protected $casts = [
        'learning_world_id' => 'integer',
        'activity_type_id' => 'integer',
        'class_id' => 'integer',
        'character_id' => 'integer',
        'stars_reward' => 'integer',
        'current_version' => 'integer',
        'sort_order' => 'integer',
        'published_at' => 'datetime',
    ];

    public function learningWorld()
    {
        return $this->belongsTo(LearningWorld::class, 'learning_world_id');
    }

    public function activityType()
    {
        return $this->belongsTo(ActivityType::class, 'activity_type_id');
    }

    public function schoolClass()
    {
        return $this->belongsTo(SchoolClass::class, 'class_id');
    }

    public function character()
    {
        return $this->belongsTo(Character::class, 'character_id');
    }

    public function creator()
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function translations()
    {
        return $this->hasMany(ActivityTranslation::class, 'activity_id');
    }

    public function configuration()
    {
        return $this->hasOne(ActivityConfiguration::class, 'activity_id')->latest('id');
    }

    public function answer()
    {
        return $this->hasOne(ActivityAnswer::class, 'activity_id')->latest('id');
    }

    public function assets()
    {
        return $this->hasMany(ActivityAsset::class, 'activity_id');
    }

    public function versions()
    {
        return $this->hasMany(ActivityVersion::class, 'activity_id')->orderByDesc('version_number');
    }

    public function reviews()
    {
        return $this->hasMany(ActivityReview::class, 'activity_id')->orderByDesc('created_at');
    }
}
