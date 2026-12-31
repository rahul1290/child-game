<?php

namespace App\Http\Controllers;

use App\Helpers\ApiResponse;
use App\Models\Activity;
use App\Models\ActivityAsset;
use App\Models\ActivityTemplate;
use App\Models\ActivityType;
use App\Models\ReleaseActivity;
use App\Services\ActivityService;
use Illuminate\Http\Request;

class ActivityController extends Controller
{
    /** @var ActivityService */
    protected $activityService;

    public function __construct(ActivityService $activityService)
    {
        $this->activityService = $activityService;
    }

    public function learningWorlds(Request $request)
    {
        $ageGroup = $request->input('age_group');
        return ApiResponse::success(
            $this->activityService->listLearningWorlds($ageGroup),
            'Learning worlds retrieved.'
        );
    }

    public function activityTypes()
    {
        return ApiResponse::success(
            ActivityType::where('is_active', true)->orderBy('id')->get(),
            'Activity types retrieved.'
        );
    }

    public function activityTemplates(Request $request)
    {
        $query = ActivityTemplate::where('is_active', true)->with('activityType');
        if ($request->filled('activity_type_id')) {
            $query->where('activity_type_id', (int) $request->input('activity_type_id'));
        }
        if ($request->filled('age_group')) {
            $query->where('age_group', $request->input('age_group'));
        }
        return ApiResponse::success($query->orderBy('id')->get(), 'Activity templates retrieved.');
    }

    public function activityAssets(Request $request)
    {
        $query = ActivityAsset::query()->orderByDesc('id');
        if ($request->filled('asset_type')) {
            $query->where('asset_type', $request->input('asset_type'));
        }
        return ApiResponse::success($query->get(), 'Activity assets retrieved.');
    }

    public function storeActivityAsset(Request $request)
    {
        $validated = $request->validate([
            'asset_key' => 'required|string|max:80|unique:activity_assets,asset_key',
            'asset_type' => 'required|in:image,svg,audio,lottie,rive',
            'name_en' => 'required|string|max:120',
            'name_hi' => 'required|string|max:120',
            'svg_content' => 'nullable|string',
            'file_path' => 'nullable|string|max:191',
            'metadata' => 'nullable|array',
        ]);

        // Reject unsafe script tags inside uploaded SVG coloring templates
        if (!empty($validated['svg_content']) && stripos($validated['svg_content'], '<script') !== false) {
            return ApiResponse::error('Unsafe SVG content rejected.', 422);
        }

        $checksum = hash('sha256', (string) ($validated['svg_content'] ?? $validated['file_path'] ?? $validated['asset_key']));

        $asset = ActivityAsset::create([
            'asset_key' => $validated['asset_key'],
            'asset_type' => $validated['asset_type'],
            'name_en' => $validated['name_en'],
            'name_hi' => $validated['name_hi'],
            'svg_content' => $validated['svg_content'] ?? null,
            'file_path' => $validated['file_path'] ?? null,
            'checksum_sha256' => $checksum,
            'asset_version' => 1,
            'metadata' => $validated['metadata'] ?? [],
        ]);

        return ApiResponse::success($asset, 'Activity asset saved.', 201);
    }

    public function index(Request $request)
    {
        $this->authorize('viewAny', Activity::class);

        $paginator = $this->activityService->listActivities(
            $request->only(['learning_world_id', 'activity_type_id', 'age_group', 'difficulty', 'status', 'search', 'per_page']),
            $request->user()
        );

        return ApiResponse::paginated($paginator, null, 'Activities retrieved.');
    }

    public function store(Request $request)
    {
        $this->authorize('create', Activity::class);

        $validated = $request->validate([
            'learning_world_id' => 'required|integer|exists:learning_worlds,id',
            'activity_type_id' => 'required|integer|exists:activity_types,id',
            'class_id' => 'nullable|integer|exists:classes,id',
            'age_group' => 'required|in:2-3,3-4,4-5',
            'difficulty' => 'required|in:easy,medium,hard',
            'character_id' => 'nullable|integer|exists:characters,id',
            'stars_reward' => 'nullable|integer|min:1|max:5',
            'sticker_key' => 'nullable|string|max:60',
            'sort_order' => 'nullable|integer|min:0',
            'translations' => 'required|array',
            'translations.en.title' => 'required|string|max:180',
            'translations.en.instruction_text' => 'required|string',
            'translations.hi.title' => 'required|string|max:180',
            'translations.hi.instruction_text' => 'required|string',
            'config_json' => 'required|array',
            'answer_json' => 'nullable|array',
            'milo_settings_json' => 'nullable|array',
            'activity_template_id' => 'nullable|integer|exists:activity_templates,id',
        ]);

        $activity = $this->activityService->createActivity($validated, $request->user());

        return ApiResponse::success($activity, 'Activity created.', 201);
    }

    public function show(Activity $activity)
    {
        $this->authorize('view', $activity);
        return ApiResponse::success($this->activityService->loadFull($activity), 'Activity retrieved.');
    }

    public function update(Request $request, Activity $activity)
    {
        $this->authorize('update', $activity);

        $validated = $request->validate([
            'learning_world_id' => 'sometimes|integer|exists:learning_worlds,id',
            'activity_type_id' => 'sometimes|integer|exists:activity_types,id',
            'age_group' => 'sometimes|in:2-3,3-4,4-5',
            'difficulty' => 'sometimes|in:easy,medium,hard',
            'stars_reward' => 'nullable|integer|min:1|max:5',
            'sticker_key' => 'nullable|string|max:60',
            'translations' => 'sometimes|array',
            'config_json' => 'sometimes|array',
            'answer_json' => 'nullable|array',
            'milo_settings_json' => 'nullable|array',
        ]);

        $updated = $this->activityService->updateActivity($activity, $validated, $request->user());

        return ApiResponse::success($updated, 'Activity updated.');
    }

    public function destroy(Activity $activity)
    {
        $this->authorize('delete', $activity);

        if ($activity->status === Activity::STATUS_PUBLISHED) {
            ReleaseActivity::where('activity_id', $activity->id)->update([
                'is_deleted_tombstone' => true,
                'change_type' => 'deleted',
            ]);
        }
        $activity->delete();

        return ApiResponse::success(null, 'Activity deleted.');
    }

    public function submit(Request $request, Activity $activity)
    {
        $this->authorize('submit', $activity);
        $updated = $this->activityService->submitForApproval($activity, $request->user());
        return ApiResponse::success($updated, 'Activity submitted for approval.');
    }

    public function pendingReviews(Request $request)
    {
        if (!$request->user()->isAdmin()) {
            return ApiResponse::error('Forbidden.', 403);
        }

        $pending = Activity::query()
            ->where('status', Activity::STATUS_PENDING)
            ->with(['learningWorld', 'activityType', 'translations', 'configuration', 'creator:id,name,email'])
            ->orderByDesc('updated_at')
            ->paginate(20);

        return ApiResponse::paginated($pending, null, 'Pending activity reviews retrieved.');
    }

    public function approve(Request $request, Activity $activity)
    {
        $this->authorize('review', $activity);
        $validated = $request->validate(['comments' => 'nullable|string|max:1000']);
        $updated = $this->activityService->reviewActivity($activity, $request->user(), 'approved', $validated['comments'] ?? null);
        return ApiResponse::success($updated, 'Activity approved.');
    }

    public function reject(Request $request, Activity $activity)
    {
        $this->authorize('review', $activity);
        $validated = $request->validate(['comments' => 'required|string|max:1000']);
        $updated = $this->activityService->reviewActivity($activity, $request->user(), 'rejected', $validated['comments']);
        return ApiResponse::success($updated, 'Activity rejected.');
    }

    public function requestChanges(Request $request, Activity $activity)
    {
        $this->authorize('review', $activity);
        $validated = $request->validate(['comments' => 'required|string|max:1000']);
        $updated = $this->activityService->reviewActivity($activity, $request->user(), 'changes_requested', $validated['comments']);
        return ApiResponse::success($updated, 'Revision requested for activity.');
    }

    public function publish(Request $request, Activity $activity)
    {
        $this->authorize('publish', $activity);
        $updated = $this->activityService->publishActivity($activity, $request->user());
        return ApiResponse::success($updated, 'Activity published and added to mobile release.');
    }

    public function saveDraft(Request $request)
    {
        $validated = $request->validate([
            'activity_id' => 'nullable|integer|exists:activities,id',
            'learning_world_id' => 'nullable|integer|exists:learning_worlds,id',
            'activity_type_id' => 'nullable|integer|exists:activity_types,id',
            'age_group' => 'nullable|in:2-3,3-4,4-5',
            'draft_payload' => 'required|array',
        ]);

        $draft = $this->activityService->saveDraft($validated, $request->user());

        return ApiResponse::success($draft, 'Activity draft saved.');
    }
}
