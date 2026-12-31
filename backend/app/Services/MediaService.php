<?php

namespace App\Services;

use App\Models\QuestionMedia;
use App\Models\User;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class MediaService
{
    const ALLOWED_IMAGE_MIMES = [
        'image/png',
        'image/jpeg',
        'image/jpg',
        'image/webp',
    ];

    const ALLOWED_AUDIO_MIMES = [
        'audio/mpeg',
        'audio/mp3',
        'audio/wav',
        'audio/x-wav',
        'audio/ogg',
    ];

    const ALLOWED_ANIMATION_MIMES = [
        'application/json',
        'text/plain',
        'application/octet-stream',
    ];

    /** @var AuditLogService */
    protected $auditLog;

    public function __construct(AuditLogService $auditLog)
    {
        $this->auditLog = $auditLog;
    }

    public function upload(UploadedFile $file, User $actor, array $meta = [])
    {
        $mime = (string) $file->getMimeType();
        $extension = strtolower((string) $file->getClientOriginalExtension());
        $size = (int) $file->getSize();
        $mediaRole = $meta['media_role'] ?? 'library_asset';

        $this->validateFile($mime, $extension, $size, $mediaRole);

        $subDir = $this->resolveDirectory($mediaRole, $extension);
        $safeFilename = Str::uuid() . '.' . $extension;
        $storedPath = $file->storeAs($subDir, $safeFilename, 'public');

        $fullPath = Storage::disk('public')->path($storedPath);
        $checksum = file_exists($fullPath) ? hash_file('sha256', $fullPath) : hash('sha256', $storedPath);

        $media = QuestionMedia::create([
            'question_id' => $meta['question_id'] ?? null,
            'uploaded_by' => $actor->id,
            'media_role' => $mediaRole,
            'disk' => 'public',
            'file_path' => $storedPath,
            'original_filename' => substr($file->getClientOriginalName(), 0, 191),
            'mime_type' => $mime,
            'file_size_bytes' => $size,
            'checksum_sha256' => $checksum,
            'alt_text_en' => $meta['alt_text_en'] ?? null,
            'alt_text_hi' => $meta['alt_text_hi'] ?? null,
            'asset_version' => 1,
        ]);

        $this->auditLog->record($actor->id, 'media.uploaded', 'question_media', $media->id, null, [
            'file_path' => $storedPath,
            'mime_type' => $mime,
            'size' => $size,
        ]);

        return $media;
    }

    protected function validateFile($mime, $extension, $size, $mediaRole)
    {
        if (in_array($extension, ['php', 'phtml', 'exe', 'bat', 'sh', 'js', 'html', 'htm', 'svg'], true)) {
            throw ValidationException::withMessages([
                'file' => ['This file extension is blocked for security reasons.'],
            ]);
        }

        if (strpos($mime, 'image/') === 0) {
            if (!in_array($mime, self::ALLOWED_IMAGE_MIMES, true)) {
                throw ValidationException::withMessages(['file' => ['Unsupported image MIME type: ' . $mime]]);
            }
            $maxBytes = (int) env('MEDIA_MAX_IMAGE_BYTES', 5242880);
            if ($size > $maxBytes) {
                throw ValidationException::withMessages(['file' => ['Image exceeds max size limit.']]);
            }
            return;
        }

        if (strpos($mime, 'audio/') === 0) {
            if (!in_array($mime, self::ALLOWED_AUDIO_MIMES, true)) {
                throw ValidationException::withMessages(['file' => ['Unsupported audio MIME type: ' . $mime]]);
            }
            $maxBytes = (int) env('MEDIA_MAX_AUDIO_BYTES', 10485760);
            if ($size > $maxBytes) {
                throw ValidationException::withMessages(['file' => ['Audio file exceeds max size limit.']]);
            }
            return;
        }

        if (in_array($extension, ['json', 'riv'], true) && in_array($mime, self::ALLOWED_ANIMATION_MIMES, true)) {
            $maxBytes = (int) env('MEDIA_MAX_ANIMATION_BYTES', 10485760);
            if ($size > $maxBytes) {
                throw ValidationException::withMessages(['file' => ['Animation file exceeds max size limit.']]);
            }
            return;
        }

        throw ValidationException::withMessages([
            'file' => ['Unsupported file type (' . $mime . ' / .' . $extension . ').'],
        ]);
    }

    protected function resolveDirectory($mediaRole, $extension)
    {
        if (in_array($extension, ['json', 'riv'], true)) {
            return 'animations';
        }
        if (in_array($mediaRole, ['prompt_audio', 'explanation_audio', 'character_audio'], true)) {
            return 'audio';
        }

        return 'media';
    }
}
