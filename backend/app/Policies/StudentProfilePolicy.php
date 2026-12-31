<?php

namespace App\Policies;

use App\Models\StudentProfile;
use App\Models\User;
use Illuminate\Auth\Access\HandlesAuthorization;

class StudentProfilePolicy
{
    use HandlesAuthorization;

    public function view(User $user, StudentProfile $studentProfile)
    {
        if ($user->isAdmin()) {
            return true;
        }

        if ($user->isStudent() && (int) $studentProfile->user_id === (int) $user->id) {
            return true;
        }

        return $user->parentProfile && (int) $studentProfile->parent_profile_id === (int) $user->parentProfile->id;
    }

    public function update(User $user, StudentProfile $studentProfile)
    {
        if ($user->isAdmin()) {
            return true;
        }

        return $user->parentProfile && (int) $studentProfile->parent_profile_id === (int) $user->parentProfile->id;
    }
}
