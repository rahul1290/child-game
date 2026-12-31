<?php

namespace App\Repositories;

use App\Models\Question;
use App\Models\User;

class QuestionRepository
{
    public function paginateForUser(User $user, array $filters = [], $perPage = 15)
    {
        $query = Question::query()
            ->with([
                'schoolClass',
                'subject',
                'topic',
                'creator:id,name,email,primary_role',
                'translations',
                'options.translations',
                'matches.translations',
                'blanks.answers',
                'primaryInteraction.interactionType',
                'characterSetting.character',
            ]);

        if ($user->isTeacher() && !$user->isAdmin()) {
            if (!empty($filters['scope']) && $filters['scope'] === 'all_visible') {
                $query->where(function ($q) use ($user) {
                    $q->where('created_by', $user->id)
                        ->orWhere('status', Question::STATUS_PUBLISHED);
                });
            } else {
                $query->where('created_by', $user->id);
            }
        }

        if (!empty($filters['class_id'])) {
            $query->where('class_id', (int) $filters['class_id']);
        }
        if (!empty($filters['subject_id'])) {
            $query->where('subject_id', (int) $filters['subject_id']);
        }
        if (!empty($filters['topic_id'])) {
            $query->where('topic_id', (int) $filters['topic_id']);
        }
        if (!empty($filters['question_type'])) {
            $query->where('question_type', $filters['question_type']);
        }
        if (!empty($filters['difficulty'])) {
            $query->where('difficulty', $filters['difficulty']);
        }
        if (!empty($filters['status'])) {
            $query->where('status', $filters['status']);
        }
        if (isset($filters['is_interactive']) && $filters['is_interactive'] !== '') {
            $query->where('is_interactive', filter_var($filters['is_interactive'], FILTER_VALIDATE_BOOLEAN));
        }
        if (!empty($filters['created_by']) && $user->isAdmin()) {
            $query->where('created_by', (int) $filters['created_by']);
        }

        if (!empty($filters['search'])) {
            $term = '%' . trim($filters['search']) . '%';
            $query->where(function ($q) use ($term) {
                $q->where('uuid', 'like', $term)
                    ->orWhereHas('translations', function ($tq) use ($term) {
                        $tq->where('question_text', 'like', $term)
                            ->orWhere('explanation_text', 'like', $term);
                    });
            });
        }

        $allowedSorts = ['id', 'created_at', 'updated_at', 'difficulty', 'status', 'current_version'];
        $sortBy = in_array($filters['sort_by'] ?? '', $allowedSorts, true) ? $filters['sort_by'] : 'created_at';
        $sortDir = strtolower($filters['sort_dir'] ?? 'desc') === 'asc' ? 'asc' : 'desc';

        $query->orderBy($sortBy, $sortDir);

        return $query->paginate(min(50, max(1, (int) $perPage)));
    }

    public function loadFull(Question $question)
    {
        return $question->load([
            'schoolClass',
            'subject',
            'topic',
            'creator:id,name,email,primary_role',
            'translations.audioMedia',
            'options.translations',
            'options.media',
            'matches.translations',
            'matches.leftMedia',
            'matches.rightMedia',
            'blanks.answers',
            'media',
            'primaryInteraction.interactionType',
            'primaryInteraction.template',
            'primaryInteraction.steps',
            'primaryInteraction.events',
            'characterSetting.character',
            'reviews.reviewer:id,name,email',
            'reviews.submitter:id,name,email',
            'versions',
        ]);
    }
}
