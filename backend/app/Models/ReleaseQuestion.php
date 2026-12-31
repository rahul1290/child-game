<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ReleaseQuestion extends Model
{
    protected $fillable = [
        'app_release_id',
        'question_id',
        'question_version_id',
        'class_id',
        'change_type',
        'is_deleted_tombstone',
        'payload_checksum',
    ];

    protected $casts = [
        'question_id' => 'integer',
        'question_version_id' => 'integer',
        'class_id' => 'integer',
        'is_deleted_tombstone' => 'boolean',
    ];

    public function release()
    {
        return $this->belongsTo(AppRelease::class, 'app_release_id');
    }

    public function questionVersion()
    {
        return $this->belongsTo(QuestionVersion::class, 'question_version_id');
    }
}
