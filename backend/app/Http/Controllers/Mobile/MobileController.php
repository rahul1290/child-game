<?php

namespace App\Http\Controllers\Mobile;

use App\Helpers\ApiResponse;
use App\Http\Controllers\Controller;
use App\Models\GameSession;
use App\Models\StudentProfile;
use App\Services\ActivityService;
use App\Services\MobileSyncService;
use Illuminate\Http\Request;

class MobileController extends Controller
{
    /** @var MobileSyncService */
    protected $syncService;

    /** @var ActivityService */
    protected $activityService;

    public function __construct(MobileSyncService $syncService, ActivityService $activityService)
    {
        $this->syncService = $syncService;
        $this->activityService = $activityService;
    }

    public function bootstrap()
    {
        return ApiResponse::success($this->syncService->bootstrap(), 'Mobile bootstrap data retrieved.');
    }

    public function sync(Request $request)
    {
        $studentProfile = $this->resolveStudentProfile($request);
        $sinceVersion = (int) $request->input('since_version', 0);
        $classId = $request->input('class_id', $studentProfile ? $studentProfile->class_id : null);
        $language = $request->input('language', $studentProfile ? $studentProfile->preferred_language : 'en');
        $deviceId = $request->input('device_identifier');

        $payload = $this->syncService->sync($studentProfile, $sinceVersion, $classId, $language, $deviceId);

        return ApiResponse::success($payload, 'Sync package prepared.');
    }

    public function acknowledge(Request $request)
    {
        $validated = $request->validate([
            'version_number' => 'required|integer|min:1',
            'student_profile_id' => 'nullable|integer|exists:student_profiles,id',
            'class_id' => 'nullable|integer|exists:classes,id',
            'language_code' => 'nullable|in:en,hi',
            'device_identifier' => 'nullable|string|max:100',
        ]);

        $studentProfile = $this->resolveStudentProfile($request);
        if (!$studentProfile) {
            return ApiResponse::error('Student profile required to acknowledge sync.', 422);
        }

        $log = $this->syncService->acknowledgeSync($studentProfile, $validated);

        return ApiResponse::success($log, 'Sync acknowledged.');
    }

    public function onlineQuestions(Request $request)
    {
        $validated = $request->validate([
            'class_id' => 'required|integer|exists:classes,id',
            'subject_id' => 'nullable|integer|exists:subjects,id',
            'language' => 'nullable|in:en,hi',
            'random' => 'nullable|boolean',
            'limit' => 'nullable|integer|min:1|max:30',
            'is_interactive' => 'nullable|boolean',
            'interaction_type' => 'nullable|string|max:60',
            'toddler_mode' => 'nullable|boolean',
        ]);

        $questions = $this->syncService->listOnlineQuestions(
            $validated['class_id'],
            $validated['subject_id'] ?? null,
            $validated['language'] ?? 'en',
            $request->boolean('random', false),
            $validated['limit'] ?? 30,
            $request->boolean('is_interactive', false),
            $validated['interaction_type'] ?? null,
            $request->boolean('toddler_mode', false)
        );

        return ApiResponse::success($questions, 'Online questions retrieved.');
    }

    public function evaluateAnswer(Request $request)
    {
        $validated = $request->validate([
            'question_id' => 'required|integer|exists:questions,id',
            'submitted_answer' => 'required|array',
        ]);

        $question = \App\Models\Question::findOrFail((int) $validated['question_id']);
        $result = $this->syncService->evaluateOnlineAnswer($question, $validated['submitted_answer']);

        return ApiResponse::success($result, 'Answer evaluated.');
    }

    public function createSession(Request $request)
    {
        $validated = $request->validate([
            'session_uuid' => 'nullable|uuid',
            'student_profile_id' => 'nullable|integer|exists:student_profiles,id',
            'game_id' => 'required|integer|exists:games,id',
            'class_id' => 'nullable|integer|exists:classes,id',
            'subject_id' => 'nullable|integer|exists:subjects,id',
            'language_code' => 'nullable|in:en,hi',
            'mode' => 'nullable|in:online,offline',
            'total_questions' => 'nullable|integer|min:0',
            'started_at' => 'nullable|date',
        ]);

        $studentProfile = $this->resolveStudentProfile($request);
        if (!$studentProfile) {
            return ApiResponse::error('Student profile not found.', 422);
        }

        $session = $this->syncService->createSession($studentProfile, $validated);

        return ApiResponse::success($session, 'Game session started.', 201);
    }

    public function submitAnswers(Request $request, GameSession $session)
    {
        $studentProfile = $this->resolveStudentProfile($request);
        if ($studentProfile && (int) $session->student_profile_id !== (int) $studentProfile->id && !$request->user()->isAdmin()) {
            return ApiResponse::error('Forbidden.', 403);
        }

        $validated = $request->validate([
            'answers' => 'required|array|min:1',
            'answers.*.question_id' => 'required|integer|exists:questions,id',
            'answers.*.question_version_id' => 'nullable|integer|exists:question_versions,id',
            'answers.*.submitted_answer' => 'required|array',
            'answers.*.time_spent_ms' => 'nullable|integer|min:0',
            'answers.*.hints_used' => 'nullable|integer|min:0',
            'answers.*.answered_at' => 'nullable|date',
        ]);

        $result = $this->syncService->recordAnswers($session, $validated['answers']);

        return ApiResponse::success($result, 'Answers evaluated and progress saved.');
    }

    public function progress(Request $request)
    {
        $studentProfile = $this->resolveStudentProfile($request);
        if (!$studentProfile) {
            return ApiResponse::error('Student profile not found.', 422);
        }

        $progress = $studentProfile->progress()->with('subject')->get();
        $rewards = $studentProfile->rewards()->orderByDesc('earned_at')->get();

        return ApiResponse::success([
            'student_profile' => $studentProfile->load('schoolClass'),
            'progress' => $progress,
            'rewards' => $rewards,
        ], 'Student progress retrieved.');
    }

    public function learningWorlds(Request $request)
    {
        return ApiResponse::success(
            $this->activityService->listLearningWorlds($request->input('age_group')),
            'Learning worlds retrieved.'
        );
    }

    public function activities(Request $request)
    {
        $items = $this->activityService->listMobileActivities(
            $request->input('world'),
            $request->input('age_group'),
            $request->input('limit', 40)
        );

        return ApiResponse::success($items, 'Toddler activities retrieved.');
    }

    public function syncActivities(Request $request)
    {
        $studentProfile = $this->resolveStudentProfile($request);
        $sinceVersion = (int) $request->input('since_version', 0);
        $ageGroup = $request->input('age_group');
        $language = $request->input('language', 'en');
        $deviceId = $request->input('device_identifier', 'flutter-app');

        $payload = $this->activityService->syncActivities($studentProfile, $sinceVersion, $ageGroup, $language, $deviceId);

        return ApiResponse::success($payload, 'Toddler activity sync package prepared.');
    }

    public function recordActivitySession(Request $request)
    {
        $validated = $request->validate([
            'session_uuid' => 'nullable|string|max:60',
            'student_profile_id' => 'nullable|integer',
            'activity_id' => 'required|integer|exists:activities,id',
            'age_group' => 'nullable|in:2-3,3-4,4-5',
            'language_code' => 'nullable|in:en,hi',
            'attempts_count' => 'nullable|integer|min:1',
            'stars_earned' => 'nullable|integer|min:1|max:5',
            'duration_ms' => 'nullable|integer|min:0',
            'sticker_emoji' => 'nullable|string|max:20',
            'completed_payload_json' => 'nullable|array',
        ]);

        $res = $this->activityService->recordActivityCompletion($validated);

        return ApiResponse::success($res, 'Activity completion saved.');
    }

    protected function resolveStudentProfile(Request $request)
    {
        $user = $request->user();
        if (!$user) {
            return null;
        }

        if ($user->studentProfile) {
            return $user->studentProfile;
        }

        if ($request->filled('student_profile_id')) {
            $profile = StudentProfile::find((int) $request->input('student_profile_id'));
            if ($profile && ($user->isAdmin() || ($user->parentProfile && (int) $profile->parent_profile_id === (int) $user->parentProfile->id))) {
                return $profile;
            }
        }

        if ($user->parentProfile) {
            return $user->parentProfile->students()->first();
        }

        return null;
    }
}
