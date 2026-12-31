<?php

namespace App\Http\Controllers;

use App\Helpers\ApiResponse;
use App\Models\Character;
use App\Models\CharacterAnimation;
use App\Models\CharacterMessageTranslation;
use App\Services\AuditLogService;
use App\Services\MediaService;
use Illuminate\Http\Request;

class CharacterController extends Controller
{
    /** @var MediaService */
    protected $mediaService;

    /** @var AuditLogService */
    protected $auditLog;

    public function __construct(MediaService $mediaService, AuditLogService $auditLog)
    {
        $this->mediaService = $mediaService;
        $this->auditLog = $auditLog;
    }

    public function index()
    {
        $characters = Character::query()
            ->where('is_active', true)
            ->with(['animations', 'messages'])
            ->get();

        return ApiResponse::success($characters, 'Characters retrieved.');
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'slug' => 'required|string|max:60|unique:characters,slug',
            'name_en' => 'required|string|max:100',
            'name_hi' => 'required|string|max:100',
            'description_en' => 'nullable|string|max:255',
            'description_hi' => 'nullable|string|max:255',
            'is_active' => 'nullable|boolean',
        ]);

        $character = Character::create($validated);
        $this->auditLog->record($request->user()->id, 'character.created', 'characters', $character->id, null, $character->toArray(), $request);

        return ApiResponse::success($character, 'Character created.', 201);
    }

    public function animations(Character $character)
    {
        return ApiResponse::success(
            $character->animations()->orderBy('state_key')->get(),
            'Character animations retrieved.'
        );
    }

    public function storeAnimation(Request $request, Character $character)
    {
        $validated = $request->validate([
            'state_key' => 'required|in:idle,talking,thinking,happy,encouraging,celebrating,wave',
            'format' => 'required|in:rive,lottie',
            'file' => 'required|file',
            'state_machine_name' => 'nullable|string|max:100',
            'artboard_name' => 'nullable|string|max:100',
            'duration_ms' => 'nullable|integer|min:100',
            'is_published' => 'nullable|boolean',
        ]);

        $media = $this->mediaService->upload($request->file('file'), $request->user(), [
            'media_role' => 'library_asset',
        ]);

        $existing = CharacterAnimation::where('character_id', $character->id)
            ->where('state_key', $validated['state_key'])
            ->where('format', $validated['format'])
            ->first();

        $animation = CharacterAnimation::updateOrCreate(
            [
                'character_id' => $character->id,
                'state_key' => $validated['state_key'],
                'format' => $validated['format'],
            ],
            [
                'file_path' => $media->file_path,
                'state_machine_name' => $validated['state_machine_name'] ?? null,
                'artboard_name' => $validated['artboard_name'] ?? null,
                'duration_ms' => $validated['duration_ms'] ?? 1500,
                'checksum_sha256' => $media->checksum_sha256,
                'asset_version' => $existing ? ($existing->asset_version + 1) : 1,
                'is_published' => array_key_exists('is_published', $validated) ? (bool) $validated['is_published'] : true,
            ]
        );

        $this->auditLog->record($request->user()->id, 'character_animation.saved', 'character_animations', $animation->id, null, $animation->toArray(), $request);

        return ApiResponse::success($animation, 'Character animation saved.', 201);
    }

    public function storeMessage(Request $request, Character $character)
    {
        $validated = $request->validate([
            'event_key' => 'required|in:greeting,question_start,thinking,correct,incorrect,level_complete',
            'language_code' => 'required|in:en,hi',
            'message_text' => 'required|string|max:500',
            'audio_path' => 'nullable|string|max:191',
        ]);

        $message = CharacterMessageTranslation::updateOrCreate(
            [
                'character_id' => $character->id,
                'event_key' => $validated['event_key'],
                'language_code' => $validated['language_code'],
            ],
            [
                'message_text' => $validated['message_text'],
                'audio_path' => $validated['audio_path'] ?? null,
            ]
        );

        return ApiResponse::success($message, 'Character message saved.', 201);
    }
}
