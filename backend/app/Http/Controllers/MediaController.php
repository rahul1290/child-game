<?php

namespace App\Http\Controllers;

use App\Helpers\ApiResponse;
use App\Models\InteractionAsset;
use App\Models\QuestionMedia;
use App\Services\MediaService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class MediaController extends Controller
{
    /** @var MediaService */
    protected $mediaService;

    public function __construct(MediaService $mediaService)
    {
        $this->mediaService = $mediaService;
    }

    public function index(Request $request)
    {
        $perPage = min(50, max(1, (int) $request->input('per_page', 24)));
        $query = QuestionMedia::query()->orderByDesc('created_at');

        if ($request->filled('media_role')) {
            $query->where('media_role', $request->input('media_role'));
        }

        if ($request->filled('search')) {
            $term = '%' . $request->input('search') . '%';
            $query->where('original_filename', 'like', $term);
        }

        $paginator = $query->paginate($perPage);

        return ApiResponse::paginated($paginator, null, 'Media assets retrieved.');
    }

    public function interactionAssets(Request $request)
    {
        $query = InteractionAsset::query()->orderBy('category')->orderBy('id');
        if ($request->filled('category')) {
            $query->where('category', $request->input('category'));
        }

        return ApiResponse::success($query->get(), 'Interaction assets retrieved.');
    }

    public function upload(Request $request)
    {
        $request->validate([
            'file' => 'required|file',
            'question_id' => 'nullable|integer|exists:questions,id',
            'media_role' => 'nullable|in:prompt_image,prompt_audio,option_image,explanation_audio,library_asset,character_audio',
            'alt_text_en' => 'nullable|string|max:191',
            'alt_text_hi' => 'nullable|string|max:191',
        ]);

        $media = $this->mediaService->upload(
            $request->file('file'),
            $request->user(),
            $request->only(['question_id', 'media_role', 'alt_text_en', 'alt_text_hi'])
        );

        return ApiResponse::success($media, 'File uploaded securely.', 201);
    }

    public function destroy(Request $request, QuestionMedia $media)
    {
        if (!$request->user()->isAdmin() && (int) $media->uploaded_by !== (int) $request->user()->id) {
            return ApiResponse::error('Forbidden.', 403);
        }

        if (Storage::disk($media->disk)->exists($media->file_path)) {
            Storage::disk($media->disk)->delete($media->file_path);
        }

        $media->delete();

        return ApiResponse::success(null, 'Media deleted.');
    }
}
