<?php

namespace App\Http\Controllers\Admin;

use App\Helpers\ApiResponse;
use App\Http\Controllers\Controller;
use App\Models\Question;
use App\Services\ApprovalService;
use Illuminate\Http\Request;

class ReviewController extends Controller
{
    /** @var ApprovalService */
    protected $approvalService;

    public function __construct(ApprovalService $approvalService)
    {
        $this->approvalService = $approvalService;
    }

    public function pending(Request $request)
    {
        $paginator = $this->approvalService->listPending($request->input('per_page', 15));

        return ApiResponse::paginated($paginator, null, 'Pending questions retrieved.');
    }

    public function approve(Request $request, Question $question)
    {
        $this->authorize('review', $question);

        $approved = $this->approvalService->approve(
            $question,
            $request->user(),
            $request->input('comments')
        );

        return ApiResponse::success($approved, 'Question approved.');
    }

    public function reject(Request $request, Question $question)
    {
        $this->authorize('review', $question);

        $validated = $request->validate([
            'comments' => 'required|string|min:3|max:1000',
        ]);

        $rejected = $this->approvalService->reject($question, $request->user(), $validated['comments']);

        return ApiResponse::success($rejected, 'Question rejected.');
    }

    public function requestChanges(Request $request, Question $question)
    {
        $this->authorize('review', $question);

        $validated = $request->validate([
            'comments' => 'required|string|min:3|max:1000',
        ]);

        $updated = $this->approvalService->requestChanges($question, $request->user(), $validated['comments']);

        return ApiResponse::success($updated, 'Changes requested on question.');
    }
}
