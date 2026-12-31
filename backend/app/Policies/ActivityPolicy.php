<?php

namespace App\Policies;

use App\Models\Activity;
use App\Models\User;
use Illuminate\Auth\Access\HandlesAuthorization;

class ActivityPolicy
{
    use HandlesAuthorization;

    public function viewAny(User $user)
    {
        return $user->isAdmin() || $user->isTeacher();
    }

    public function view(User $user, Activity $activity)
    {
        if ($user->isAdmin()) {
            return true;
        }
        if ($user->isTeacher()) {
            return (int) $activity->created_by === (int) $user->id
                || $activity->status === Activity::STATUS_PUBLISHED;
        }
        return $activity->status === Activity::STATUS_PUBLISHED;
    }

    public function create(User $user)
    {
        return $user->isAdmin() || $user->isTeacher();
    }

    public function update(User $user, Activity $activity)
    {
        if ($user->isAdmin()) {
            return true;
        }
        if (!$user->isTeacher()) {
            return false;
        }
        if ((int) $activity->created_by !== (int) $user->id) {
            return false;
        }
        return in_array($activity->status, [
            Activity::STATUS_DRAFT,
            Activity::STATUS_REJECTED,
            Activity::STATUS_CHANGES_REQUESTED,
            Activity::STATUS_PUBLISHED,
        ], true);
    }

    public function delete(User $user, Activity $activity)
    {
        if ($user->isAdmin()) {
            return true;
        }
        return $user->isTeacher()
            && (int) $activity->created_by === (int) $user->id
            && $activity->status === Activity::STATUS_DRAFT;
    }

    public function submit(User $user, Activity $activity)
    {
        if ($user->isAdmin()) {
            return true;
        }
        return $user->isTeacher() && (int) $activity->created_by === (int) $user->id;
    }

    public function review(User $user, Activity $activity)
    {
        return $user->isAdmin();
    }

    public function publish(User $user, Activity $activity)
    {
        return $user->isAdmin();
    }
}
