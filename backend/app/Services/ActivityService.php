<?php

namespace App\Services;

use App\Models\Activity;
use App\Models\ActivityAnswer;
use App\Models\ActivityConfiguration;
use App\Models\ActivityEditorDraft;
use App\Models\ActivityProgress;
use App\Models\ActivityReview;
use App\Models\ActivityReward;
use App\Models\ActivitySession;
use App\Models\ActivityTranslation;
use App\Models\ActivityType;
use App\Models\ActivityVersion;
use App\Models\AppRelease;
use App\Models\LearningWorld;
use App\Models\ReleaseActivity;
use App\Models\StudentProfile;
use App\Models\StudentSyncLog;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class ActivityService
{
    /** @var AuditLogService */
    protected $auditLog;

    public function __construct(AuditLogService $auditLog)
    {
        $this->auditLog = $auditLog;
    }

    public function listActivities(array $filters, User $user)
    {
        $query = Activity::query()->with([
            'learningWorld',
            'activityType',
            'translations',
            'configuration',
            'answer',
            'creator:id,name,email',
        ]);

        if ($user->isTeacher() && !$user->isAdmin()) {
            $query->where('created_by', $user->id);
        }

        if (!empty($filters['learning_world_id'])) {
            $query->where('learning_world_id', (int) $filters['learning_world_id']);
        }
        if (!empty($filters['activity_type_id'])) {
            $query->where('activity_type_id', (int) $filters['activity_type_id']);
        }
        if (!empty($filters['age_group'])) {
            $query->where('age_group', $filters['age_group']);
        }
        if (!empty($filters['difficulty'])) {
            $query->where('difficulty', $filters['difficulty']);
        }
        if (!empty($filters['status'])) {
            $query->where('status', $filters['status']);
        }
        if (!empty($filters['search'])) {
            $term = '%' . $filters['search'] . '%';
            $query->whereHas('translations', function ($q) use ($term) {
                $q->where('title', 'like', $term)
                    ->orWhere('instruction_text', 'like', $term);
            });
        }

        $perPage = min(50, max(1, (int) ($filters['per_page'] ?? 15)));

        return $query->orderByDesc('updated_at')->paginate($perPage);
    }

    public function loadFull(Activity $activity)
    {
        return $activity->load([
            'learningWorld',
            'activityType',
            'character',
            'translations',
            'configuration',
            'answer',
            'assets',
            'versions',
            'reviews.reviewer:id,name',
            'creator:id,name,email',
        ]);
    }

    public function createActivity(array $data, User $actor)
    {
        return DB::transaction(function () use ($data, $actor) {
            $type = ActivityType::findOrFail((int) $data['activity_type_id']);
            $this->validateActivityConfig($type->slug, $data['config_json'] ?? []);

            $activity = Activity::create([
                'uuid' => (string) Str::uuid(),
                'learning_world_id' => (int) $data['learning_world_id'],
                'activity_type_id' => $type->id,
                'class_id' => isset($data['class_id']) ? (int) $data['class_id'] : null,
                'age_group' => $data['age_group'] ?? '2-3',
                'difficulty' => $data['difficulty'] ?? 'easy',
                'status' => Activity::STATUS_DRAFT,
                'character_id' => isset($data['character_id']) ? (int) $data['character_id'] : null,
                'stars_reward' => (int) ($data['stars_reward'] ?? 1),
                'sticker_key' => $data['sticker_key'] ?? null,
                'current_version' => 1,
                'sort_order' => (int) ($data['sort_order'] ?? 0),
                'created_by' => $actor->id,
                'updated_by' => $actor->id,
            ]);

            $this->syncTranslations($activity, $data['translations']);
            $this->saveConfigurationAndAnswer($activity, $data, $type);
            $this->createVersionSnapshot($activity, $actor, false);

            $this->auditLog->record($actor->id, 'activity.created', 'activities', $activity->id, null, $activity->toArray());

            return $this->loadFull($activity);
        });
    }

    public function updateActivity(Activity $activity, array $data, User $actor)
    {
        return DB::transaction(function () use ($activity, $data, $actor) {
            $oldValues = $activity->toArray();
            $wasPublished = $activity->status === Activity::STATUS_PUBLISHED;

            $typeId = isset($data['activity_type_id']) ? (int) $data['activity_type_id'] : $activity->activity_type_id;
            $type = ActivityType::findOrFail($typeId);

            if (isset($data['config_json'])) {
                $this->validateActivityConfig($type->slug, $data['config_json']);
            }

            $nextVersion = $wasPublished ? ($activity->current_version + 1) : $activity->current_version;
            $nextStatus = $wasPublished ? Activity::STATUS_DRAFT : $activity->status;
            if (!$wasPublished && in_array($activity->status, [Activity::STATUS_REJECTED, Activity::STATUS_CHANGES_REQUESTED], true)) {
                $nextStatus = Activity::STATUS_DRAFT;
            }

            $activity->update([
                'learning_world_id' => isset($data['learning_world_id']) ? (int) $data['learning_world_id'] : $activity->learning_world_id,
                'activity_type_id' => $type->id,
                'class_id' => array_key_exists('class_id', $data) ? $data['class_id'] : $activity->class_id,
                'age_group' => $data['age_group'] ?? $activity->age_group,
                'difficulty' => $data['difficulty'] ?? $activity->difficulty,
                'status' => $nextStatus,
                'character_id' => array_key_exists('character_id', $data) ? $data['character_id'] : $activity->character_id,
                'stars_reward' => isset($data['stars_reward']) ? (int) $data['stars_reward'] : $activity->stars_reward,
                'sticker_key' => array_key_exists('sticker_key', $data) ? $data['sticker_key'] : $activity->sticker_key,
                'current_version' => $nextVersion,
                'updated_by' => $actor->id,
            ]);

            if (!empty($data['translations'])) {
                $this->syncTranslations($activity, $data['translations']);
            }
            if (isset($data['config_json']) || isset($data['answer_json']) || isset($data['milo_settings_json'])) {
                $this->saveConfigurationAndAnswer($activity, $data, $type);
            }

            $this->createVersionSnapshot($activity, $actor, false);
            $this->auditLog->record($actor->id, 'activity.updated', 'activities', $activity->id, $oldValues, $activity->toArray());

            return $this->loadFull($activity);
        });
    }

    public function submitForApproval(Activity $activity, User $actor)
    {
        if (!in_array($activity->status, [Activity::STATUS_DRAFT, Activity::STATUS_REJECTED, Activity::STATUS_CHANGES_REQUESTED], true)) {
            throw ValidationException::withMessages([
                'status' => ['Only draft, rejected, or revision-requested activities can be submitted.'],
            ]);
        }

        $old = $activity->toArray();
        $activity->update([
            'status' => Activity::STATUS_PENDING,
            'updated_by' => $actor->id,
        ]);

        $this->auditLog->record($actor->id, 'activity.submitted', 'activities', $activity->id, $old, $activity->toArray());

        return $this->loadFull($activity);
    }

    public function reviewActivity(Activity $activity, User $admin, $decision, $comments = null)
    {
        if (!$admin->isAdmin()) {
            throw ValidationException::withMessages(['role' => ['Only administrators can review activities.']]);
        }

        return DB::transaction(function () use ($activity, $admin, $decision, $comments) {
            $old = $activity->toArray();
            $statusMap = [
                'approved' => Activity::STATUS_APPROVED,
                'rejected' => Activity::STATUS_REJECTED,
                'changes_requested' => Activity::STATUS_CHANGES_REQUESTED,
            ];
            $nextStatus = $statusMap[$decision] ?? Activity::STATUS_CHANGES_REQUESTED;

            ActivityReview::create([
                'activity_id' => $activity->id,
                'reviewer_id' => $admin->id,
                'decision' => $decision,
                'comments' => $comments,
                'reviewed_version' => $activity->current_version,
            ]);

            $activity->update([
                'status' => $nextStatus,
                'approved_by' => $decision === 'approved' ? $admin->id : $activity->approved_by,
                'updated_by' => $admin->id,
            ]);

            $this->auditLog->record($admin->id, 'activity.' . $decision, 'activities', $activity->id, $old, $activity->toArray());

            return $this->loadFull($activity);
        });
    }

    public function publishActivity(Activity $activity, User $admin)
    {
        if (!$admin->isAdmin()) {
            throw ValidationException::withMessages(['role' => ['Only administrators can publish activities.']]);
        }

        if (!in_array($activity->status, [Activity::STATUS_APPROVED, Activity::STATUS_PUBLISHED], true)) {
            throw ValidationException::withMessages([
                'status' => ['Activity must be approved by an administrator before publishing.'],
            ]);
        }

        return DB::transaction(function () use ($activity, $admin) {
            $now = now();
            $activity->update([
                'status' => Activity::STATUS_PUBLISHED,
                'approved_by' => $activity->approved_by ?: $admin->id,
                'published_at' => $now,
                'updated_by' => $admin->id,
            ]);

            $version = $this->createVersionSnapshot($activity, $admin, true);

            // Attach to latest published AppRelease or create a new release for mobile incremental sync
            $latestRelease = AppRelease::query()
                ->where('status', AppRelease::STATUS_PUBLISHED)
                ->orderByDesc('version_number')
                ->first();

            $nextVerNum = $latestRelease ? ($latestRelease->version_number + 1) : 1;
            $release = AppRelease::create([
                'version_number' => $nextVerNum,
                'release_notes' => 'Published toddler activity #' . $activity->id,
                'min_renderer_version' => 1,
                'manifest_checksum' => $version->checksum_sha256,
                'status' => AppRelease::STATUS_PUBLISHED,
                'published_by' => $admin->id,
                'published_at' => $now,
            ]);

            ReleaseActivity::updateOrCreate(
                [
                    'app_release_id' => $release->id,
                    'activity_id' => $activity->id,
                ],
                [
                    'activity_version_id' => $version->id,
                    'age_group' => $activity->age_group,
                    'change_type' => $activity->current_version > 1 ? 'updated' : 'added',
                    'is_deleted_tombstone' => false,
                    'payload_checksum' => $version->checksum_sha256,
                ]
            );

            $this->auditLog->record($admin->id, 'activity.published', 'activities', $activity->id, null, [
                'release_version' => $release->version_number,
                'activity_version' => $version->version_number,
            ]);

            return $this->loadFull($activity);
        });
    }

    public function formatPublishedActivity(Activity $activity)
    {
        $translations = [];
        foreach ($activity->translations as $tr) {
            $translations[$tr->language_code] = [
                'title' => $tr->title,
                'instruction_text' => $tr->instruction_text,
                'hint_text' => $tr->hint_text,
                'positive_feedback' => $tr->positive_feedback,
                'audio_path' => $tr->audio_path,
            ];
        }

        $config = $activity->configuration;
        $answer = $activity->answer;
        $typeSlug = $activity->activityType ? $activity->activityType->slug : 'object_counting';
        $worldSlug = $activity->learningWorld ? $activity->learningWorld->slug : 'color-world';

        return [
            'id' => $activity->id,
            'uuid' => $activity->uuid,
            'learning_world_id' => $activity->learning_world_id,
            'learning_world_slug' => $worldSlug,
            'activity_type_id' => $activity->activity_type_id,
            'activity_type' => $typeSlug,
            'age_group' => $activity->age_group,
            'difficulty' => $activity->difficulty,
            'stars_reward' => $activity->stars_reward,
            'sticker_key' => $activity->sticker_key,
            'version_number' => $activity->current_version,
            'sort_order' => $activity->sort_order,
            'translations' => $translations,
            'config_json' => $config ? $config->config_json : [],
            'milo_settings' => $config ? $config->milo_settings_json : [],
            'answer_type' => $answer ? $answer->answer_type : 'match',
            'answer_json' => $answer ? $answer->answer_json : [],
            'assets' => $activity->assets->map(function ($asset) {
                return [
                    'asset_key' => $asset->asset_key,
                    'asset_type' => $asset->asset_type,
                    'file_path' => $asset->file_path,
                    'svg_content' => $asset->svg_content,
                    'checksum_sha256' => $asset->checksum_sha256,
                    'asset_version' => $asset->asset_version,
                ];
            })->values(),
        ];
    }

    public function listLearningWorlds($ageGroup = null)
    {
        return LearningWorld::query()
            ->where('is_active', true)
            ->orderBy('sort_order')
            ->get()
            ->map(function ($world) use ($ageGroup) {
                $countQuery = Activity::query()
                    ->where('learning_world_id', $world->id)
                    ->where('status', Activity::STATUS_PUBLISHED);
                if (!empty($ageGroup)) {
                    $countQuery->where('age_group', $ageGroup);
                }
                $arr = $world->toArray();
                $arr['published_activities_count'] = $countQuery->count();
                return $arr;
            })
            ->values();
    }

    public function listMobileActivities($worldSlug = null, $ageGroup = null, $limit = 40)
    {
        $query = Activity::query()
            ->where('status', Activity::STATUS_PUBLISHED)
            ->with(['learningWorld', 'activityType', 'translations', 'configuration', 'answer', 'assets'])
            ->orderBy('sort_order')
            ->orderBy('id');

        if (!empty($worldSlug)) {
            $query->whereHas('learningWorld', function ($q) use ($worldSlug) {
                if (is_numeric($worldSlug)) {
                    $q->where('id', (int) $worldSlug);
                } else {
                    $q->where('slug', $worldSlug);
                }
            });
        }

        if (!empty($ageGroup)) {
            $query->where('age_group', $ageGroup);
        }

        return $query->limit(min(60, max(1, (int) $limit)))
            ->get()
            ->map(function ($activity) {
                return $this->formatPublishedActivity($activity);
            })
            ->values();
    }

    public function syncActivities($studentProfile, $sinceVersion = 0, $ageGroup = null, $language = 'en', $deviceIdentifier = 'flutter-mobile')
    {
        $latestRelease = AppRelease::query()
            ->where('status', AppRelease::STATUS_PUBLISHED)
            ->orderByDesc('version_number')
            ->first();

        $latestVersion = $latestRelease ? (int) $latestRelease->version_number : 1;

        $activities = $this->listMobileActivities(null, $ageGroup, 60);

        $deletedIds = [];
        if ($sinceVersion > 0) {
            $deletedIds = ReleaseActivity::query()
                ->whereHas('release', function ($q) use ($sinceVersion, $latestVersion) {
                    $q->where('version_number', '>', (int) $sinceVersion)
                        ->where('version_number', '<=', $latestVersion);
                })
                ->where('is_deleted_tombstone', true)
                ->pluck('activity_id')
                ->unique()
                ->values()
                ->all();
        }

        if ($studentProfile) {
            StudentSyncLog::create([
                'student_profile_id' => $studentProfile->id,
                'app_release_id' => $latestRelease ? $latestRelease->id : null,
                'last_acknowledged_version' => $latestVersion,
                'language_code' => $language,
                'sync_status' => 'downloaded',
                'device_identifier' => $deviceIdentifier,
                'synced_at' => now(),
            ]);
        }

        return [
            'latest_version' => $latestVersion,
            'since_version' => (int) $sinceVersion,
            'age_group' => $ageGroup,
            'learning_worlds' => $this->listLearningWorlds($ageGroup),
            'activities' => $activities,
            'deleted_activity_ids' => $deletedIds,
        ];
    }

    public function recordActivityCompletion(array $payload)
    {
        return DB::transaction(function () use ($payload) {
            $studentId = (int) ($payload['student_profile_id'] ?? 1);
            $student = StudentProfile::find($studentId);
            $activity = Activity::with('translations')->find((int) $payload['activity_id']);
            if (!$activity) {
                throw ValidationException::withMessages(['activity_id' => ['Activity not found.']]);
            }

            // Never punish or deduct stars for toddlers
            $starsEarned = max(1, (int) ($payload['stars_earned'] ?? $activity->stars_reward ?? 1));

            $session = ActivitySession::updateOrCreate(
                ['session_uuid' => $payload['session_uuid'] ?? (string) Str::uuid()],
                [
                    'student_profile_id' => $student ? $student->id : $studentId,
                    'learning_world_id' => $activity->learning_world_id,
                    'activity_id' => $activity->id,
                    'age_group' => $payload['age_group'] ?? $activity->age_group,
                    'language_code' => $payload['language_code'] ?? 'en',
                    'completed' => true,
                    'attempts_count' => max(1, (int) ($payload['attempts_count'] ?? 1)),
                    'stars_earned' => $starsEarned,
                    'duration_ms' => max(0, (int) ($payload['duration_ms'] ?? 0)),
                    'completed_at' => now(),
                ]
            );

            $progress = ActivityProgress::firstOrNew([
                'student_profile_id' => $student ? $student->id : $studentId,
                'activity_id' => $activity->id,
            ]);
            $progress->learning_world_id = $activity->learning_world_id;
            $progress->age_group = $activity->age_group;
            $progress->completions_count = ($progress->completions_count ?? 0) + 1;
            $progress->stars_earned = ($progress->stars_earned ?? 0) + $starsEarned;
            $progress->last_played_at = now();
            if (!empty($payload['completed_payload_json'])) {
                $progress->completed_payload_json = $payload['completed_payload_json'];
            }
            $progress->save();

            $newRewards = [];
            if ($student) {
                $student->increment('stars_total', $starsEarned);
                $student->increment('xp_total', $starsEarned * 10);

                if (!empty($activity->sticker_key)) {
                    $exists = ActivityReward::where('student_profile_id', $student->id)
                        ->where('reward_key', $activity->sticker_key)
                        ->exists();
                    if (!$exists) {
                        $enTr = $activity->translations->where('language_code', 'en')->first();
                        $hiTr = $activity->translations->where('language_code', 'hi')->first();
                        $newRewards[] = ActivityReward::create([
                            'student_profile_id' => $student->id,
                            'activity_id' => $activity->id,
                            'reward_type' => 'sticker',
                            'reward_key' => $activity->sticker_key,
                            'title_en' => $enTr ? ($enTr->title . ' Sticker') : 'Toddler Sticker',
                            'title_hi' => $hiTr ? ($hiTr->title . ' स्टिकर') : 'प्यारा स्टिकर',
                            'icon_emoji' => $payload['sticker_emoji'] ?? '🌟',
                            'earned_at' => now(),
                        ]);
                    }
                }
            }

            return [
                'session' => $session,
                'progress' => $progress,
                'rewards' => $newRewards,
            ];
        });
    }

    public function saveDraft(array $payload, User $user)
    {
        return ActivityEditorDraft::updateOrCreate(
            [
                'user_id' => $user->id,
                'activity_id' => isset($payload['activity_id']) ? (int) $payload['activity_id'] : null,
            ],
            [
                'learning_world_id' => isset($payload['learning_world_id']) ? (int) $payload['learning_world_id'] : null,
                'activity_type_id' => isset($payload['activity_type_id']) ? (int) $payload['activity_type_id'] : null,
                'age_group' => $payload['age_group'] ?? null,
                'draft_payload' => $payload['draft_payload'],
            ]
        );
    }

    protected function validateActivityConfig($typeSlug, array $config)
    {
        if (empty($config)) {
            throw ValidationException::withMessages([
                'config_json' => ['Activity configuration cannot be empty.'],
            ]);
        }
        $schemaVersion = (int) ($config['schema_version'] ?? 1);
        if ($schemaVersion < 1) {
            throw ValidationException::withMessages([
                'config_json' => ['schema_version must be >= 1.'],
            ]);
        }
        // Reject raw script keys for safety
        $encoded = json_encode($config);
        if ($encoded && (stripos($encoded, '<script') !== false)) {
            throw ValidationException::withMessages([
                'config_json' => ['Executable scripts are not permitted inside activity configs.'],
            ]);
        }
    }

    protected function syncTranslations(Activity $activity, array $translations)
    {
        foreach ($translations as $lang => $row) {
            if (!in_array($lang, ['en', 'hi'], true)) {
                continue;
            }
            ActivityTranslation::updateOrCreate(
                [
                    'activity_id' => $activity->id,
                    'language_code' => $lang,
                ],
                [
                    'title' => $row['title'] ?? 'Toddler Activity',
                    'instruction_text' => $row['instruction_text'] ?? 'Let us play!',
                    'hint_text' => $row['hint_text'] ?? null,
                    'positive_feedback' => $row['positive_feedback'] ?? null,
                    'audio_path' => $row['audio_path'] ?? null,
                ]
            );
        }
    }

    protected function saveConfigurationAndAnswer(Activity $activity, array $data, ActivityType $type)
    {
        $configJson = $data['config_json'] ?? [];
        if (!isset($configJson['schema_version'])) {
            $configJson['schema_version'] = $type->current_schema_version;
        }
        if (!isset($configJson['activity_type'])) {
            $configJson['activity_type'] = $type->slug;
        }

        ActivityConfiguration::updateOrCreate(
            ['activity_id' => $activity->id],
            [
                'activity_template_id' => isset($data['activity_template_id']) ? (int) $data['activity_template_id'] : null,
                'schema_version' => (int) ($configJson['schema_version'] ?? 1),
                'renderer_version' => (int) ($data['renderer_version'] ?? 1),
                'config_json' => $configJson,
                'milo_settings_json' => $data['milo_settings_json'] ?? [
                    'intro_state' => 'waving',
                    'success_state' => 'celebrating',
                    'encourage_state' => 'encouraging',
                ],
            ]
        );

        $answerJson = $data['answer_json'] ?? ($configJson['answer'] ?? ['type' => 'completion']);
        ActivityAnswer::updateOrCreate(
            ['activity_id' => $activity->id],
            [
                'answer_type' => $data['answer_type'] ?? ($answerJson['type'] ?? 'completion'),
                'answer_json' => $answerJson,
            ]
        );
    }

    protected function createVersionSnapshot(Activity $activity, User $actor, $isPublished)
    {
        $full = $this->loadFull($activity);
        $snapshot = $this->formatPublishedActivity($full);
        $checksum = hash('sha256', json_encode($snapshot));

        return ActivityVersion::updateOrCreate(
            [
                'activity_id' => $activity->id,
                'version_number' => $activity->current_version,
            ],
            [
                'snapshot_json' => $snapshot,
                'checksum_sha256' => $checksum,
                'is_published' => (bool) $isPublished,
                'created_by' => $actor->id,
                'published_at' => $isPublished ? now() : null,
            ]
        );
    }
}
