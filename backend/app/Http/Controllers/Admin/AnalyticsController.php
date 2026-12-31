<?php

namespace App\Http\Controllers\Admin;

use App\Helpers\ApiResponse;
use App\Http\Controllers\Controller;
use App\Models\GameSession;
use App\Models\StudentProfile;
use App\Models\StudentProgress;
use App\Models\StudentSyncLog;
use Illuminate\Support\Facades\DB;

class AnalyticsController extends Controller
{
    public function index()
    {
        $sessionSummary = GameSession::query()
            ->select(
                DB::raw('COUNT(*) as total_sessions'),
                DB::raw('SUM(total_questions) as total_questions_answered'),
                DB::raw('SUM(correct_count) as total_correct'),
                DB::raw('SUM(stars_earned) as total_stars_awarded'),
                DB::raw('SUM(CASE WHEN mode = "offline" THEN 1 ELSE 0 END) as offline_sessions')
            )
            ->first();

        $subjectMastery = StudentProgress::query()
            ->join('subjects', 'student_progress.subject_id', '=', 'subjects.id')
            ->select(
                'subjects.code',
                'subjects.name_en',
                'subjects.name_hi',
                DB::raw('AVG(student_progress.mastery_percent) as avg_mastery'),
                DB::raw('SUM(student_progress.questions_attempted) as attempts')
            )
            ->groupBy('subjects.id', 'subjects.code', 'subjects.name_en', 'subjects.name_hi')
            ->get();

        $recentSessions = GameSession::query()
            ->with(['studentProfile:id,display_name,class_id', 'game:id,name_en,name_hi'])
            ->orderByDesc('created_at')
            ->limit(15)
            ->get();

        $recentSyncs = StudentSyncLog::query()
            ->orderByDesc('created_at')
            ->limit(15)
            ->get();

        $topStudents = StudentProfile::query()
            ->with('schoolClass:id,name_en,name_hi')
            ->orderByDesc('stars_total')
            ->limit(10)
            ->get(['id', 'display_name', 'class_id', 'stars_total', 'xp_total', 'preferred_language']);

        return ApiResponse::success([
            'summary' => $sessionSummary,
            'subject_mastery' => $subjectMastery,
            'recent_sessions' => $recentSessions,
            'recent_syncs' => $recentSyncs,
            'top_students' => $topStudents,
        ], 'Analytics retrieved.');
    }
}
