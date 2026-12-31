<?php

namespace App\Http\Controllers\Teacher;

use App\Helpers\ApiResponse;
use App\Http\Controllers\Controller;
use App\Models\Question;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class TeacherDashboardController extends Controller
{
    public function stats(Request $request)
    {
        $teacherId = $request->user()->id;

        $counts = Question::query()
            ->where('created_by', $teacherId)
            ->select('status', DB::raw('COUNT(*) as total'))
            ->groupBy('status')
            ->pluck('total', 'status')
            ->toArray();

        $recentFeedback = Question::query()
            ->where('created_by', $teacherId)
            ->whereIn('status', [Question::STATUS_REJECTED, Question::STATUS_CHANGES_REQUESTED, Question::STATUS_APPROVED])
            ->with(['translations', 'reviews.reviewer:id,name'])
            ->orderByDesc('updated_at')
            ->limit(10)
            ->get();

        return ApiResponse::success([
            'totals' => [
                'total' => array_sum($counts),
                'draft' => (int) ($counts[Question::STATUS_DRAFT] ?? 0),
                'pending' => (int) ($counts[Question::STATUS_PENDING] ?? 0),
                'approved' => (int) ($counts[Question::STATUS_APPROVED] ?? 0),
                'published' => (int) ($counts[Question::STATUS_PUBLISHED] ?? 0),
                'rejected' => (int) ($counts[Question::STATUS_REJECTED] ?? 0),
                'changes_requested' => (int) ($counts[Question::STATUS_CHANGES_REQUESTED] ?? 0),
            ],
            'recent_feedback' => $recentFeedback,
        ], 'Teacher dashboard statistics retrieved.');
    }
}
