<?php

namespace App\Http\Controllers\Admin;

use App\Helpers\ApiResponse;
use App\Http\Controllers\Controller;
use App\Models\Question;
use App\Services\PublishingService;
use Illuminate\Http\Request;

class ReleaseController extends Controller
{
    /** @var PublishingService */
    protected $publishingService;

    public function __construct(PublishingService $publishingService)
    {
        $this->publishingService = $publishingService;
    }

    public function index(Request $request)
    {
        $paginator = $this->publishingService->listReleases($request->input('per_page', 15));

        return ApiResponse::paginated($paginator, null, 'Releases retrieved.');
    }

    public function publish(Request $request)
    {
        $this->authorize('publish', Question::class);

        $validated = $request->validate([
            'question_ids' => 'nullable|array',
            'question_ids.*' => 'integer|exists:questions,id',
            'release_notes' => 'nullable|string|max:1000',
        ]);

        $release = $this->publishingService->publishRelease(
            $request->user(),
            $validated['question_ids'] ?? [],
            $validated['release_notes'] ?? null
        );

        return ApiResponse::success($release, 'Release published successfully.', 201);
    }
}
