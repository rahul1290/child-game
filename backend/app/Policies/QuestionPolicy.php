<?php

namespace App\Policies;

use App\Models\Question;
use App\Models\User;
use Illuminate\Auth\Access\HandlesAuthorization;

class QuestionPolicy
{
    use HandlesAuthorization;

    public function viewAny(User $user)
    {
        return $user->hasAnyRole([User::ROLE_ADMIN, User::ROLE_TEACHER]);
    }

    public function view(User $user, Question $question)
    {
        if ($user->isAdmin()) {
            return true;
        }

        if ($user->isTeacher()) {
            return (int) $question->created_by === (int) $user->id
                || $question->status === Question::STATUS_PUBLISHED;
        }

        return false;
    }

    public function create(User $user)
    {
        return $user->hasAnyRole([User::ROLE_ADMIN, User::ROLE_TEACHER]);
    }

    public function update(User $user, Question $question)
    {
        if ($user->isAdmin()) {
            return true;
        }

        if (!$user->isTeacher() || (int) $question->created_by !== (int) $user->id) {
            return false;
        }

        return in_array($question->status, [
            Question::STATUS_DRAFT,
            Question::STATUS_REJECTED,
            Question::STATUS_CHANGES_REQUESTED,
            Question::STATUS_PUBLISHED, // Editing published spawns a new draft version
        ], true);
    }

    public function delete(User $user, Question $question)
    {
        if ($user->isAdmin()) {
            return true;
        }

        return $user->isTeacher()
            && (int) $question->created_by === (int) $user->id
            && in_array($question->status, [
                Question::STATUS_DRAFT,
                Question::STATUS_REJECTED,
                Question::STATUS_CHANGES_REQUESTED,
            ], true);
    }

    public function submit(User $user, Question $question)
    {
        if ($user->isAdmin()) {
            return true;
        }

        return $user->isTeacher()
            && (int) $question->created_by === (int) $user->id
            && in_array($question->status, [
                Question::STATUS_DRAFT,
                Question::STATUS_REJECTED,
                Question::STATUS_CHANGES_REQUESTED,
            ], true);
    }

    public function review(User $user, Question $question)
    {
        return $user->isAdmin();
    }

    public function publish(User $user)
    {
        return $user->isAdmin();
    }
}
