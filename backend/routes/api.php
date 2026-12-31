<?php

use App\Helpers\ApiResponse;
use App\Http\Controllers\AcademicController;
use App\Http\Controllers\ActivityController;
use App\Http\Controllers\Admin\AcademicManagementController;
use App\Http\Controllers\Admin\AnalyticsController;
use App\Http\Controllers\Admin\DashboardController;
use App\Http\Controllers\Admin\ReleaseController;
use App\Http\Controllers\Admin\ReviewController;
use App\Http\Controllers\Admin\TeacherManagementController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\CharacterController;
use App\Http\Controllers\GameController;
use App\Http\Controllers\InteractionController;
use App\Http\Controllers\MediaController;
use App\Http\Controllers\Mobile\MobileController;
use App\Http\Controllers\QuestionController;
use App\Http\Controllers\Teacher\TeacherDashboardController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    Route::get('/health', function () {
        return ApiResponse::success([
            'service' => 'kids-learning-platform-api',
            'status' => 'healthy',
        ], 'API healthy.');
    });

    // Public Authentication & Parent Onboarding
    Route::prefix('auth')->group(function () {
        Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:20,1');
        Route::post('/register-parent', [AuthController::class, 'registerParent'])->middleware('throttle:10,1');

        Route::middleware('auth:sanctum')->group(function () {
            Route::post('/logout', [AuthController::class, 'logout']);
            Route::get('/me', [AuthController::class, 'me']);
            Route::post('/student-profiles', [AuthController::class, 'createStudentProfile'])
                ->middleware('role:parent,admin');
            Route::post('/student-profiles/{studentProfile}/token', [AuthController::class, 'issueStudentToken'])
                ->middleware('role:parent,admin');
        });
    });

    // Public / Bootstrap Read Endpoints
    Route::get('/classes', [AcademicController::class, 'classes']);
    Route::get('/subjects', [AcademicController::class, 'subjects']);
    Route::get('/topics', [AcademicController::class, 'topics']);
    Route::get('/games', [GameController::class, 'index']);
    Route::get('/characters', [CharacterController::class, 'index']);
    Route::get('/characters/{character}/animations', [CharacterController::class, 'animations']);
    Route::get('/mobile/bootstrap', [MobileController::class, 'bootstrap']);
    Route::get('/mobile/play-questions', [MobileController::class, 'onlineQuestions']);
    Route::post('/mobile/evaluate-answer', [MobileController::class, 'evaluateAnswer']);
    Route::get('/learning-worlds', [ActivityController::class, 'learningWorlds']);
    Route::get('/mobile/learning-worlds', [MobileController::class, 'learningWorlds']);
    Route::get('/mobile/activities', [MobileController::class, 'activities']);
    Route::get('/mobile/activities/sync', [MobileController::class, 'syncActivities']);
    Route::post('/mobile/activities/sessions', [MobileController::class, 'recordActivitySession']);

    // Question, Interaction, Media & Teacher Workspace (Admin & Teacher)
    Route::middleware(['auth:sanctum', 'role:admin,teacher'])->group(function () {
        Route::get('/teacher/stats', [TeacherDashboardController::class, 'stats']);

        Route::get('/questions', [QuestionController::class, 'index']);
        Route::post('/questions', [QuestionController::class, 'store']);
        Route::post('/questions/bulk-import', [QuestionController::class, 'bulkImport']);
        Route::get('/questions/{question}', [QuestionController::class, 'show']);
        Route::put('/questions/{question}', [QuestionController::class, 'update']);
        Route::delete('/questions/{question}', [QuestionController::class, 'destroy']);
        Route::post('/questions/{question}/submit', [QuestionController::class, 'submit']);
        Route::post('/questions/{question}/preview', [QuestionController::class, 'preview']);

        Route::get('/interaction-types', [InteractionController::class, 'types']);
        Route::get('/interaction-templates', [InteractionController::class, 'templates']);
        Route::get('/editor-components', [InteractionController::class, 'editorComponents']);
        Route::post('/questions/{question}/interaction', [InteractionController::class, 'storeOrUpdateForQuestion']);
        Route::put('/questions/{question}/interaction', [InteractionController::class, 'storeOrUpdateForQuestion']);
        Route::get('/editor-drafts', [InteractionController::class, 'listEditorDrafts']);
        Route::post('/editor-drafts', [InteractionController::class, 'autosaveEditorDraft']);

        Route::get('/media', [MediaController::class, 'index']);
        Route::get('/interaction-assets', [MediaController::class, 'interactionAssets']);
        Route::post('/media/upload', [MediaController::class, 'upload']);
        Route::delete('/media/{media}', [MediaController::class, 'destroy']);

        // Toddler Activity Management (Teacher & Admin)
        Route::get('/activity-types', [ActivityController::class, 'activityTypes']);
        Route::get('/activity-templates', [ActivityController::class, 'activityTemplates']);
        Route::get('/activity-assets', [ActivityController::class, 'activityAssets']);
        Route::post('/activity-assets', [ActivityController::class, 'storeActivityAsset']);
        Route::get('/activities', [ActivityController::class, 'index']);
        Route::post('/activities', [ActivityController::class, 'store']);
        Route::post('/activities/drafts', [ActivityController::class, 'saveDraft']);
        Route::get('/activities/{activity}', [ActivityController::class, 'show']);
        Route::put('/activities/{activity}', [ActivityController::class, 'update']);
        Route::delete('/activities/{activity}', [ActivityController::class, 'destroy']);
        Route::post('/activities/{activity}/submit', [ActivityController::class, 'submit']);
    });

    // Approval Workflow & Admin Management (Admin Only)
    Route::middleware(['auth:sanctum', 'role:admin'])->group(function () {
        Route::get('/reviews/pending', [ReviewController::class, 'pending']);
        Route::post('/questions/{question}/approve', [ReviewController::class, 'approve']);
        Route::post('/questions/{question}/reject', [ReviewController::class, 'reject']);
        Route::post('/questions/{question}/request-changes', [ReviewController::class, 'requestChanges']);

        Route::get('/activity-reviews/pending', [ActivityController::class, 'pendingReviews']);
        Route::post('/activities/{activity}/approve', [ActivityController::class, 'approve']);
        Route::post('/activities/{activity}/reject', [ActivityController::class, 'reject']);
        Route::post('/activities/{activity}/request-changes', [ActivityController::class, 'requestChanges']);
        Route::post('/activities/{activity}/publish', [ActivityController::class, 'publish']);

        Route::post('/characters', [CharacterController::class, 'store']);
        Route::post('/characters/{character}/animations', [CharacterController::class, 'storeAnimation']);
        Route::post('/characters/{character}/messages', [CharacterController::class, 'storeMessage']);

        Route::prefix('admin')->group(function () {
            Route::get('/dashboard/stats', [DashboardController::class, 'stats']);
            Route::get('/analytics', [AnalyticsController::class, 'index']);

            Route::post('/classes', [AcademicManagementController::class, 'storeClass']);
            Route::put('/classes/{schoolClass}', [AcademicManagementController::class, 'updateClass']);
            Route::post('/subjects', [AcademicManagementController::class, 'storeSubject']);
            Route::put('/subjects/{subject}', [AcademicManagementController::class, 'updateSubject']);
            Route::post('/topics', [AcademicManagementController::class, 'storeTopic']);
            Route::put('/topics/{topic}', [AcademicManagementController::class, 'updateTopic']);

            Route::get('/teachers', [TeacherManagementController::class, 'index']);
            Route::post('/teachers', [TeacherManagementController::class, 'store']);
            Route::patch('/teachers/{teacher}/status', [TeacherManagementController::class, 'updateStatus']);

            Route::post('/games', [GameController::class, 'store']);
            Route::put('/games/{game}', [GameController::class, 'update']);

            Route::get('/releases', [ReleaseController::class, 'index']);
            Route::post('/releases/publish', [ReleaseController::class, 'publish']);
        });
    });

    // Mobile Student & Parent Gameplay / Offline Sync Routes
    Route::middleware(['auth:sanctum', 'role:student,parent,admin'])->prefix('mobile')->group(function () {
        Route::get('/sync', [MobileController::class, 'sync']);
        Route::post('/sync/acknowledge', [MobileController::class, 'acknowledge']);
        Route::get('/online-questions', [MobileController::class, 'onlineQuestions']);
        Route::post('/sessions', [MobileController::class, 'createSession']);
        Route::post('/sessions/{session}/answers', [MobileController::class, 'submitAnswers']);
        Route::get('/progress', [MobileController::class, 'progress']);
    });
});
