<?php

namespace App\Services;

use App\Models\AppRelease;
use App\Models\CharacterAnimation;
use App\Models\Question;
use App\Models\QuestionMedia;
use App\Models\QuestionReview;
use App\Models\QuestionVersion;
use App\Models\ReleaseAsset;
use App\Models\ReleaseQuestion;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class PublishingService
{
    /** @var QuestionService */
    protected $questionService;

    /** @var AuditLogService */
    protected $auditLog;

    public function __construct(QuestionService $questionService, AuditLogService $auditLog)
    {
        $this->questionService = $questionService;
        $this->auditLog = $auditLog;
    }

    public function listReleases($perPage = 15)
    {
        return AppRelease::query()
            ->with(['publisher:id,name,email'])
            ->withCount(['releaseQuestions', 'releaseAssets'])
            ->orderByDesc('version_number')
            ->paginate(min(50, max(1, (int) $perPage)));
    }

    /**
     * Publish approved questions (and optional specific question IDs or tombstones) into a new immutable AppRelease.
     *
     * @param User $admin
     * @param array $questionIds
     * @param string|null $releaseNotes
     * @return AppRelease
     * @throws ValidationException
     */
    public function publishRelease(User $admin, array $questionIds = [], $releaseNotes = null)
    {
        return DB::transaction(function () use ($admin, $questionIds, $releaseNotes) {
            $approvedQuery = Question::query()->where('status', Question::STATUS_APPROVED);
            if (!empty($questionIds)) {
                $approvedQuery->whereIn('id', $questionIds);
            }
            $approvedQuestions = $approvedQuery->get();

            // Also detect previously released questions that have since been soft-deleted or archived -> tombstones
            $previouslyReleasedIds = ReleaseQuestion::query()
                ->where('is_deleted_tombstone', false)
                ->pluck('question_id')
                ->unique()
                ->all();

            $alreadyTombstonedIds = ReleaseQuestion::query()
                ->where('is_deleted_tombstone', true)
                ->pluck('question_id')
                ->unique()
                ->all();

            $deletedOrArchived = collect();
            if (!empty($previouslyReleasedIds)) {
                $deletedOrArchived = Question::withTrashed()
                    ->whereIn('id', $previouslyReleasedIds)
                    ->whereNotIn('id', $alreadyTombstonedIds)
                    ->where(function ($q) {
                        $q->whereNotNull('deleted_at')
                            ->orWhere('status', Question::STATUS_ARCHIVED);
                    })
                    ->get();
            }

            if ($approvedQuestions->isEmpty() && $deletedOrArchived->isEmpty()) {
                throw ValidationException::withMessages([
                    'questions' => ['No approved questions or pending deletions are available to publish.'],
                ]);
            }

            $nextVersionNumber = ((int) AppRelease::max('version_number')) + 1;

            $release = AppRelease::create([
                'version_number' => $nextVersionNumber,
                'release_notes' => $releaseNotes ?: ('Release v' . $nextVersionNumber),
                'min_renderer_version' => 1,
                'status' => AppRelease::STATUS_PUBLISHED,
                'published_by' => $admin->id,
                'published_at' => now(),
            ]);

            $manifestItems = [];

            foreach ($approvedQuestions as $question) {
                $wasEverReleased = in_array($question->id, $previouslyReleasedIds, true);
                $snapshot = $this->questionService->buildVersionSnapshot($question);
                $payloadChecksum = hash('sha256', json_encode($snapshot));

                $version = QuestionVersion::updateOrCreate(
                    [
                        'question_id' => $question->id,
                        'version_number' => $question->current_version,
                    ],
                    [
                        'status' => Question::STATUS_PUBLISHED,
                        'snapshot_payload' => $snapshot,
                        'created_by' => $question->created_by,
                        'approved_by' => $admin->id,
                        'published_at' => now(),
                        'is_locked' => true,
                    ]
                );

                $question->update([
                    'status' => Question::STATUS_PUBLISHED,
                    'published_version_id' => $version->id,
                ]);

                QuestionReview::create([
                    'question_id' => $question->id,
                    'question_version_id' => $version->id,
                    'submitted_by' => $question->created_by,
                    'reviewed_by' => $admin->id,
                    'action' => 'published',
                    'comments' => 'Published in release v' . $nextVersionNumber,
                    'reviewed_at' => now(),
                ]);

                $changeType = $wasEverReleased ? 'updated' : 'added';

                ReleaseQuestion::create([
                    'app_release_id' => $release->id,
                    'question_id' => $question->id,
                    'question_version_id' => $version->id,
                    'class_id' => $question->class_id,
                    'change_type' => $changeType,
                    'is_deleted_tombstone' => false,
                    'payload_checksum' => $payloadChecksum,
                ]);

                $manifestItems[] = [
                    'question_id' => $question->id,
                    'version' => $version->version_number,
                    'change_type' => $changeType,
                    'checksum' => $payloadChecksum,
                ];
            }

            foreach ($deletedOrArchived as $removedQuestion) {
                ReleaseQuestion::create([
                    'app_release_id' => $release->id,
                    'question_id' => $removedQuestion->id,
                    'question_version_id' => $removedQuestion->published_version_id,
                    'class_id' => $removedQuestion->class_id,
                    'change_type' => 'deleted',
                    'is_deleted_tombstone' => true,
                    'payload_checksum' => null,
                ]);

                $manifestItems[] = [
                    'question_id' => $removedQuestion->id,
                    'change_type' => 'deleted',
                    'tombstone' => true,
                ];
            }

            $this->attachReleaseAssets($release, $approvedQuestions->pluck('id')->all());

            $manifestChecksum = hash('sha256', json_encode($manifestItems));
            $release->update(['manifest_checksum' => $manifestChecksum]);

            $this->auditLog->record($admin->id, 'release.published', 'app_releases', $release->id, null, [
                'version_number' => $release->version_number,
                'questions_count' => $approvedQuestions->count(),
                'tombstones_count' => $deletedOrArchived->count(),
                'manifest_checksum' => $manifestChecksum,
            ]);

            return $release->load(['releaseQuestions', 'releaseAssets']);
        });
    }

    protected function attachReleaseAssets(AppRelease $release, array $questionIds)
    {
        if (!empty($questionIds)) {
            $mediaItems = QuestionMedia::whereIn('question_id', $questionIds)->get();
            foreach ($mediaItems as $media) {
                ReleaseAsset::updateOrCreate(
                    ['app_release_id' => $release->id, 'asset_key' => 'media_' . $media->id],
                    [
                        'asset_type' => 'question_media',
                        'file_path' => $media->file_path,
                        'checksum_sha256' => $media->checksum_sha256,
                        'file_size_bytes' => $media->file_size_bytes,
                        'asset_version' => $media->asset_version,
                    ]
                );
            }
        }

        $charAnimations = CharacterAnimation::where('is_published', true)->get();
        foreach ($charAnimations as $anim) {
            ReleaseAsset::updateOrCreate(
                ['app_release_id' => $release->id, 'asset_key' => 'char_anim_' . $anim->id],
                [
                    'asset_type' => 'character_animation',
                    'file_path' => $anim->file_path,
                    'checksum_sha256' => $anim->checksum_sha256 ?: hash('sha256', $anim->file_path),
                    'file_size_bytes' => 0,
                    'asset_version' => $anim->asset_version,
                ]
            );
        }
    }
}
