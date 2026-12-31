<?php

namespace App\Services;

use App\Models\Question;
use App\Models\QuestionReview;
use App\Models\QuestionVersion;
use App\Models\User;
use App\Repositories\QuestionRepository;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class ApprovalService
{
    /** @var QuestionRepository */
    protected $questionRepository;

    /** @var QuestionService */
    protected $questionService;

    /** @var AuditLogService */
    protected $auditLog;

    public function __construct(
        QuestionRepository $questionRepository,
        QuestionService $questionService,
        AuditLogService $auditLog
    ) {
        $this->questionRepository = $questionRepository;
        $this->questionService = $questionService;
        $this->auditLog = $auditLog;
    }

    public function listPending($perPage = 15)
    {
        return Question::query()
            ->where('status', Question::STATUS_PENDING)
            ->with([
                'schoolClass',
                'subject',
                'topic',
                'creator:id,name,email',
                'translations',
                'primaryInteraction.interactionType',
                'reviews',
            ])
            ->orderBy('updated_at', 'asc')
            ->paginate(min(50, max(1, (int) $perPage)));
    }

    public function approve(Question $question, User $admin, $comments = null)
    {
        return $this->transition($question, $admin, Question::STATUS_APPROVED, 'approved', $comments);
    }

    public function reject(Question $question, User $admin, $comments)
    {
        return $this->transition($question, $admin, Question::STATUS_REJECTED, 'rejected', $comments);
    }

    public function requestChanges(Question $question, User $admin, $comments)
    {
        return $this->transition($question, $admin, Question::STATUS_CHANGES_REQUESTED, 'changes_requested', $comments);
    }

    protected function transition(Question $question, User $admin, $targetStatus, $reviewAction, $comments = null)
    {
        if ($question->status !== Question::STATUS_PENDING) {
            throw ValidationException::withMessages([
                'status' => ['Only pending questions can be reviewed. Current status: ' . $question->status],
            ]);
        }

        return DB::transaction(function () use ($question, $admin, $targetStatus, $reviewAction, $comments) {
            $oldStatus = $question->status;
            $question->update(['status' => $targetStatus]);

            $version = QuestionVersion::where('question_id', $question->id)
                ->where('version_number', $question->current_version)
                ->first();

            if ($version) {
                $version->update([
                    'status' => $targetStatus,
                    'approved_by' => $targetStatus === Question::STATUS_APPROVED ? $admin->id : $version->approved_by,
                ]);
            }

            QuestionReview::create([
                'question_id' => $question->id,
                'question_version_id' => $version ? $version->id : null,
                'submitted_by' => $question->created_by,
                'reviewed_by' => $admin->id,
                'action' => $reviewAction,
                'comments' => $comments,
                'reviewed_at' => now(),
            ]);

            $this->auditLog->record($admin->id, 'question.' . $reviewAction, 'questions', $question->id, [
                'status' => $oldStatus,
            ], [
                'status' => $targetStatus,
                'comments' => $comments,
            ]);

            return $this->questionRepository->loadFull($question);
        });
    }
}
