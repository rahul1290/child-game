<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class QuestionMedia extends Model
{
    protected $table = 'question_media';

    protected $fillable = [
        'question_id',
        'uploaded_by',
        'media_role',
        'disk',
        'file_path',
        'original_filename',
        'mime_type',
        'file_size_bytes',
        'checksum_sha256',
        'width',
        'height',
        'duration_ms',
        'alt_text_en',
        'alt_text_hi',
        'asset_version',
    ];

    protected $casts = [
        'file_size_bytes' => 'integer',
        'width' => 'integer',
        'height' => 'integer',
        'duration_ms' => 'integer',
        'asset_version' => 'integer',
    ];

    public function question()
    {
        return $this->belongsTo(Question::class, 'question_id');
    }

    public function uploader()
    {
        return $this->belongsTo(User::class, 'uploaded_by');
    }
}
