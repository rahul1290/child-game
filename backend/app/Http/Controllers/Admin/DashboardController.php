<?php

namespace App\Http\Controllers\Admin;

use App\Helpers\ApiResponse;
use App\Http\Controllers\Controller;
use App\Models\AppRelease;
use App\Models\GameSession;
use App\Models\Question;
use App\Models\SchoolClass;
use App\Models\StudentProfile;
use App\Models\Subject;
use App\Models\User;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    public function stats()
    {
        $statusCounts = Question::query()
            ->select('status', DB::raw('COUNT(*) as total'))
            ->groupBy('status')
            ->pluck('total', 'status')
            ->toArray();

        $bySubject = Subject::query()
            ->leftJoin('questions', function ($join) {
                $join->on('subjects.id', '=', 'questions.subject_id')
                    ->whereNull('questions.deleted_at');
            })
            ->select('subjects.id', 'subjects.code', 'subjects.name_en', 'subjects.name_hi', DB::raw('COUNT(questions.id) as total_questions'))
            ->groupBy('subjects.id', 'subjects.code', 'subjects.name_en', 'subjects.name_hi')
            ->orderBy('subjects.sort_order')
            ->get();

        $byClass = SchoolClass::query()
            ->leftJoin('questions', function ($join) {
                $join->on('classes.id', '=', 'questions.class_id')
                    ->whereNull('questions.deleted_at');
            })
            ->select('classes.id', 'classes.grade_number', 'classes.name_en', 'classes.name_hi', DB::raw('COUNT(questions.id) as total_questions'))
            ->groupBy('classes.id', 'classes.grade_number', 'classes.name_en', 'classes.name_hi')
            ->orderBy('classes.grade_number')
            ->get();

        $latestRelease = AppRelease::query()
            ->where('status', AppRelease::STATUS_PUBLISHED)
            ->orderByDesc('version_number')
            ->first();

        return ApiResponse::success([
            'totals' => [
                'total_questions' => array_sum($statusCounts),
                'published_questions' => (int) ($statusCounts[Question::STATUS_PUBLISHED] ?? 0),
                'approved_questions' => (int) ($statusCounts[Question::STATUS_APPROVED] ?? 0),
                'draft_questions' => (int) ($statusCounts[Question::STATUS_DRAFT] ?? 0),
                'pending_questions' => (int) ($statusCounts[Question::STATUS_PENDING] ?? 0),
                'rejected_questions' => (int) ($statusCounts[Question::STATUS_REJECTED] ?? 0),
                'changes_requested_questions' => (int) ($statusCounts[Question::STATUS_CHANGES_REQUESTED] ?? 0),
                'total_teachers' => User::where('primary_role', User::ROLE_TEACHER)->count(),
                'total_students' => StudentProfile::count(),
                'total_game_sessions' => GameSession::count(),
                'latest_release_version' => $latestRelease ? $latestRelease->version_number : 0,
            ],
            'questions_by_subject' => $bySubject,
            'questions_by_class' => $byClass,
        ], 'Admin dashboard statistics retrieved.');
    }
}
