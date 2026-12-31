<?php

namespace App\Services;

use App\Models\AppRelease;
use App\Models\Character;
use App\Models\Game;
use App\Models\GameSession;
use App\Models\GameSessionAnswer;
use App\Models\LearningWorld;
use App\Models\Question;
use App\Models\ReleaseAsset;
use App\Models\ReleaseQuestion;
use App\Models\SchoolClass;
use App\Models\StudentProfile;
use App\Models\StudentProgress;
use App\Models\StudentReward;
use App\Models\StudentSyncLog;
use App\Models\Subject;
use App\Models\Topic;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class MobileSyncService
{
    /** @var QuestionEvaluationService */
    protected $evaluationService;

    /** @var QuestionService */
    protected $questionService;

    public function __construct(
        QuestionEvaluationService $evaluationService,
        QuestionService $questionService
    ) {
        $this->evaluationService = $evaluationService;
        $this->questionService = $questionService;
    }

    public function bootstrap()
    {
        $latestRelease = AppRelease::query()
            ->where('status', AppRelease::STATUS_PUBLISHED)
            ->orderByDesc('version_number')
            ->first();

        return [
            'classes' => SchoolClass::where('is_active', true)->orderBy('sort_order')->get(),
            'subjects' => Subject::where('is_active', true)->orderBy('sort_order')->get(),
            'topics' => Topic::where('is_active', true)->orderBy('sort_order')->get(),
            'games' => Game::where('is_active', true)->orderBy('sort_order')->get(),
            'learning_worlds' => LearningWorld::where('is_active', true)->orderBy('sort_order')->get(),
            'characters' => Character::where('is_active', true)
                ->with(['animations' => function ($q) {
                    $q->where('is_published', true);
                }, 'messages'])
                ->get(),
            'latest_release' => $latestRelease ? [
                'id' => $latestRelease->id,
                'version_number' => $latestRelease->version_number,
                'min_renderer_version' => $latestRelease->min_renderer_version,
                'manifest_checksum' => $latestRelease->manifest_checksum,
                'published_at' => $latestRelease->published_at,
            ] : null,
        ];
    }

    /**
     * Incremental synchronization payload for offline SQLite pack.
     *
     * @param StudentProfile|null $studentProfile
     * @param int $sinceVersion
     * @param int|null $classId
     * @param string|null $language
     * @param string|null $deviceId
     * @return array
     */
    public function sync(
        StudentProfile $studentProfile = null,
        $sinceVersion = 0,
        $classId = null,
        $language = null,
        $deviceId = null
    ) {
        $latestRelease = AppRelease::query()
            ->where('status', AppRelease::STATUS_PUBLISHED)
            ->orderByDesc('version_number')
            ->first();

        if (!$latestRelease) {
            return [
                'latest_version' => 0,
                'release_id' => null,
                'min_renderer_version' => 1,
                'manifest_checksum' => null,
                'questions' => [],
                'deleted_question_ids' => [],
                'assets' => [],
            ];
        }

        $targetReleases = AppRelease::query()
            ->where('status', AppRelease::STATUS_PUBLISHED)
            ->where('version_number', '>', (int) $sinceVersion)
            ->orderBy('version_number')
            ->get();

        $releaseIds = $targetReleases->pluck('id')->all();

        $questionsMap = [];
        $deletedIds = [];

        if (!empty($releaseIds)) {
            $rqQuery = ReleaseQuestion::query()
                ->whereIn('app_release_id', $releaseIds)
                ->with(['questionVersion', 'release'])
                ->orderBy('app_release_id');

            if ($classId) {
                $rqQuery->where('class_id', (int) $classId);
            }

            foreach ($rqQuery->get() as $rq) {
                if ($rq->is_deleted_tombstone) {
                    unset($questionsMap[$rq->question_id]);
                    $deletedIds[$rq->question_id] = (int) $rq->question_id;
                } elseif ($rq->questionVersion) {
                    unset($deletedIds[$rq->question_id]);
                    $snapshot = $rq->questionVersion->snapshot_payload;
                    if ($language && isset($snapshot['translations'][$language])) {
                        $snapshot['preferred_translation'] = $snapshot['translations'][$language];
                    }
                    $snapshot['question_version_id'] = $rq->question_version_id;
                    $snapshot['version_number'] = $rq->questionVersion->version_number;
                    $snapshot['payload_checksum'] = $rq->payload_checksum;
                    $questionsMap[$rq->question_id] = $snapshot;
                }
            }
        }

        $assets = ReleaseAsset::query()
            ->whereIn('app_release_id', $releaseIds)
            ->get()
            ->unique('asset_key')
            ->values();

        if ($studentProfile) {
            StudentSyncLog::create([
                'student_profile_id' => $studentProfile->id,
                'app_release_id' => $latestRelease->id,
                'last_acknowledged_version' => (int) $sinceVersion,
                'class_id' => $classId,
                'language_code' => $language,
                'sync_status' => 'downloaded',
                'device_identifier' => $deviceId,
                'synced_at' => now(),
            ]);
        }

        return [
            'latest_version' => $latestRelease->version_number,
            'release_id' => $latestRelease->id,
            'min_renderer_version' => $latestRelease->min_renderer_version,
            'manifest_checksum' => $latestRelease->manifest_checksum,
            'questions' => array_values($questionsMap),
            'deleted_question_ids' => array_values($deletedIds),
            'assets' => $assets,
        ];
    }

    public function acknowledgeSync(StudentProfile $studentProfile, array $data)
    {
        $release = AppRelease::where('version_number', (int) $data['version_number'])->first();

        return StudentSyncLog::create([
            'student_profile_id' => $studentProfile->id,
            'app_release_id' => $release ? $release->id : null,
            'last_acknowledged_version' => (int) $data['version_number'],
            'class_id' => $data['class_id'] ?? $studentProfile->class_id,
            'language_code' => $data['language_code'] ?? $studentProfile->preferred_language,
            'sync_status' => 'acknowledged',
            'device_identifier' => $data['device_identifier'] ?? null,
            'synced_at' => now(),
        ]);
    }

    /**
     * Online student-facing questions WITHOUT canonical answer keys or option correctness flags.
     */
    public function listOnlineQuestions(
        $classId,
        $subjectId = null,
        $language = 'en',
        $random = false,
        $limit = 30,
        $onlyInteractive = false,
        $interactionType = null,
        $toddlerMode = false
    ) {
        $limit = min(30, max(1, (int) $limit));
        $baseQuery = Question::query()
            ->where('status', Question::STATUS_PUBLISHED)
            ->with([
                'translations',
                'options.translations',
                'matches.translations',
                'blanks',
                'primaryInteraction.interactionType',
                'characterSetting.character',
            ]);

        if ($toddlerMode) {
            // Toddlers (ages 2-5) play visual tap/drag/count/choice questions—no keyboard typing
            $baseQuery->where('question_type', '!=', Question::TYPE_FILL_BLANK)
                ->where('difficulty', 'easy');
        }

        if ($onlyInteractive) {
            $baseQuery->where('is_interactive', true);
        }

        if ($interactionType) {
            $baseQuery->whereHas('primaryInteraction.interactionType', function ($q) use ($interactionType) {
                $q->where('slug', $interactionType);
            });
        }

        $query = (clone $baseQuery)
            ->where('class_id', (int) $classId)
            ->when($subjectId, function ($q) use ($subjectId) {
                $q->where('subject_id', (int) $subjectId);
            });

        if ($random) {
            $query->inRandomOrder();
        }

        $questions = $query->limit($limit)->get();

        // Fallback across classes when filtering by interactive type or subject if this class has none yet
        if ($questions->isEmpty() && ($onlyInteractive || $interactionType)) {
            $fallback = clone $baseQuery;
            if ($random) {
                $fallback->inRandomOrder();
            }
            $questions = $fallback->limit($limit)->get();
        } elseif ($questions->isEmpty() && $subjectId) {
            $fallback = (clone $baseQuery)->where('subject_id', (int) $subjectId);
            if ($random) {
                $fallback->inRandomOrder();
            }
            $questions = $fallback->limit($limit)->get();
        } elseif ($questions->isEmpty() && !$subjectId) {
            $questions = (clone $baseQuery)->inRandomOrder()->limit($limit)->get();
        }

        // Guarantee at least one interactive question in Play Now and Subject-wise rounds
        if (!$onlyInteractive && !$interactionType && $questions->where('is_interactive', true)->isEmpty()) {
            $interactivePick = (clone $baseQuery)
                ->where('is_interactive', true)
                ->where('class_id', (int) $classId)
                ->when($subjectId, function ($q) use ($subjectId) {
                    $q->where('subject_id', (int) $subjectId);
                })
                ->inRandomOrder()
                ->first();

            if (!$interactivePick && $subjectId) {
                $interactivePick = (clone $baseQuery)
                    ->where('is_interactive', true)
                    ->where('subject_id', (int) $subjectId)
                    ->inRandomOrder()
                    ->first();
            }

            if (!$interactivePick) {
                $interactivePick = (clone $baseQuery)
                    ->where('is_interactive', true)
                    ->inRandomOrder()
                    ->first();
            }

            if ($interactivePick) {
                if ($questions->count() >= $limit) {
                    $questions = $questions->slice(0, max(0, $limit - 1))->push($interactivePick);
                } else {
                    $questions = $questions->push($interactivePick);
                }
                if ($random) {
                    $questions = $questions->shuffle()->values();
                }
            }
        }

        return $questions->map(function ($question) use ($language) {
            return $this->questionService->buildPreviewPayload($question, $language, false);
        })->values();
    }

    public function evaluateOnlineAnswer(Question $question, array $submittedAnswer)
    {
        $evaluation = $this->evaluationService->evaluate($question, $submittedAnswer);
        $question->loadMissing('translations');
        $enExp = optional($question->translations->firstWhere('language_code', 'en'))->explanation_text;
        $hiExp = optional($question->translations->firstWhere('language_code', 'hi'))->explanation_text;

        return [
            'question_id' => $question->id,
            'is_correct' => $evaluation['is_correct'],
            'points_awarded' => $evaluation['points_awarded'],
            'explanation' => [
                'en' => $enExp,
                'hi' => $hiExp,
            ],
        ];
    }

    public function createSession(StudentProfile $studentProfile, array $data)
    {
        $sessionUuid = $data['session_uuid'] ?? (string) Str::uuid();

        $existing = GameSession::where('session_uuid', $sessionUuid)->first();
        if ($existing) {
            return $existing;
        }

        return GameSession::create([
            'session_uuid' => $sessionUuid,
            'student_profile_id' => $studentProfile->id,
            'game_id' => (int) $data['game_id'],
            'class_id' => (int) ($data['class_id'] ?? $studentProfile->class_id),
            'subject_id' => $data['subject_id'] ?? null,
            'language_code' => $data['language_code'] ?? $studentProfile->preferred_language,
            'mode' => $data['mode'] ?? 'online',
            'total_questions' => (int) ($data['total_questions'] ?? 0),
            'started_at' => $data['started_at'] ?? now(),
        ]);
    }

    public function recordAnswers(GameSession $session, array $answersPayload)
    {
        return DB::transaction(function () use ($session, $answersPayload) {
            $results = [];
            $studentProfile = $session->studentProfile;

            foreach ($answersPayload as $item) {
                $question = Question::findOrFail((int) $item['question_id']);

                $existingAnswer = GameSessionAnswer::where('game_session_id', $session->id)
                    ->where('question_id', $question->id)
                    ->first();
                if ($existingAnswer) {
                    $results[] = $existingAnswer;
                    continue;
                }

                $evaluation = $this->evaluationService->evaluate($question, $item['submitted_answer'] ?? []);
                $isCorrect = $evaluation['is_correct'];
                $points = $evaluation['points_awarded'];

                $answerRecord = GameSessionAnswer::create([
                    'game_session_id' => $session->id,
                    'question_id' => $question->id,
                    'question_version_id' => $item['question_version_id'] ?? $question->published_version_id,
                    'submitted_answer' => $item['submitted_answer'] ?? [],
                    'is_correct' => $isCorrect,
                    'points_awarded' => $points,
                    'time_spent_ms' => (int) ($item['time_spent_ms'] ?? 0),
                    'hints_used' => (int) ($item['hints_used'] ?? 0),
                    'answered_at' => $item['answered_at'] ?? now(),
                ]);

                $this->updateStudentProgress($studentProfile, $question, $isCorrect);
                $results[] = $answerRecord;
            }

            $allAnswers = $session->answers()->get();
            $correctCount = $allAnswers->where('is_correct', true)->count();
            $score = (int) $allAnswers->sum('points_awarded');
            $starsEarned = $correctCount > 0 ? max(1, (int) ceil($correctCount / 2)) : 0;

            $previousStars = (int) $session->stars_earned;
            $deltaStars = max(0, $starsEarned - $previousStars);

            $session->update([
                'total_questions' => max($session->total_questions, $allAnswers->count()),
                'correct_count' => $correctCount,
                'score' => $score,
                'stars_earned' => $starsEarned,
                'completed_at' => now(),
                'synced_at' => now(),
            ]);

            if ($deltaStars > 0 || $score > 0) {
                $studentProfile->increment('stars_total', $deltaStars);
                $studentProfile->increment('xp_total', $score);
                $studentProfile->forceFill(['last_active_at' => now()])->save();
                $this->awardMilestoneRewards($studentProfile->fresh(), $session->fresh());
            }

            return [
                'session' => $session->fresh(),
                'answers' => $results,
                'student_profile' => $studentProfile->fresh(),
            ];
        });
    }

    protected function updateStudentProgress(StudentProfile $studentProfile, Question $question, $isCorrect)
    {
        $progress = StudentProgress::firstOrNew([
            'student_profile_id' => $studentProfile->id,
            'class_id' => $question->class_id,
            'subject_id' => $question->subject_id,
            'topic_id' => $question->topic_id,
        ]);

        $progress->questions_attempted = ((int) $progress->questions_attempted) + 1;
        if ($isCorrect) {
            $progress->questions_correct = ((int) $progress->questions_correct) + 1;
            $progress->total_stars = ((int) $progress->total_stars) + 1;
        }
        $progress->mastery_percent = $progress->questions_attempted > 0
            ? round(($progress->questions_correct / $progress->questions_attempted) * 100, 2)
            : 0;
        $progress->last_played_at = now();
        $progress->save();
    }

    protected function awardMilestoneRewards(StudentProfile $studentProfile, GameSession $session)
    {
        if ($studentProfile->stars_total >= 1) {
            StudentReward::firstOrCreate(
                ['student_profile_id' => $studentProfile->id, 'reward_key' => 'first_star'],
                [
                    'title_en' => 'First Star Explorer',
                    'title_hi' => 'पहला तारा खोजी',
                    'stars_cost' => 0,
                    'badge_icon' => 'star',
                    'earned_at' => now(),
                ]
            );
        }

        if ($session->total_questions > 0 && $session->correct_count >= $session->total_questions) {
            StudentReward::firstOrCreate(
                ['student_profile_id' => $studentProfile->id, 'reward_key' => 'perfect_round'],
                [
                    'title_en' => 'Milo Perfect Round',
                    'title_hi' => 'माइलो परफेक्ट राउंड',
                    'stars_cost' => 0,
                    'badge_icon' => 'trophy',
                    'earned_at' => now(),
                ]
            );
        }
    }
}
