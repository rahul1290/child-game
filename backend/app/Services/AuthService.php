<?php

namespace App\Services;

use App\Models\ParentProfile;
use App\Models\Role;
use App\Models\StudentProfile;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class AuthService
{
    /** @var AuditLogService */
    protected $auditLog;

    public function __construct(AuditLogService $auditLog)
    {
        $this->auditLog = $auditLog;
    }

    public function login(array $credentials, Request $request = null)
    {
        $identifier = $credentials['email'] ?? ($credentials['username'] ?? null);
        $user = User::query()
            ->where(function ($q) use ($identifier) {
                $q->where('email', $identifier)
                    ->orWhere('username', $identifier);
            })
            ->with(['roles', 'parentProfile.students.schoolClass', 'studentProfile.schoolClass'])
            ->first();

        if (!$user || !$user->password || !Hash::check($credentials['password'], $user->password)) {
            throw ValidationException::withMessages([
                'email' => ['The provided credentials are incorrect.'],
            ]);
        }

        if (!$user->is_active) {
            throw ValidationException::withMessages([
                'email' => ['This account has been deactivated.'],
            ]);
        }

        $user->forceFill(['last_login_at' => now()])->save();

        $deviceName = $credentials['device_name'] ?? 'api-client';
        $token = $user->createToken($deviceName)->plainTextToken;

        $this->auditLog->record($user->id, 'auth.login', 'users', $user->id, null, [
            'role' => $user->primary_role,
            'device' => $deviceName,
        ], $request);

        return [
            'token' => $token,
            'user' => $user,
        ];
    }

    public function registerParent(array $data, Request $request = null)
    {
        return DB::transaction(function () use ($data, $request) {
            $user = User::create([
                'name' => $data['name'],
                'email' => $data['email'],
                'primary_role' => User::ROLE_PARENT,
                'is_active' => true,
                'password' => Hash::make($data['password']),
                'last_login_at' => now(),
            ]);

            $parentRole = Role::where('slug', User::ROLE_PARENT)->first();
            if ($parentRole) {
                $user->roles()->attach($parentRole->id);
            }

            $parentProfile = ParentProfile::create([
                'user_id' => $user->id,
                'display_name' => $data['name'],
                'preferred_language' => $data['preferred_language'] ?? 'en',
                'pin_hash' => !empty($data['parent_pin']) ? Hash::make($data['parent_pin']) : null,
                'consent_accepted_at' => now(),
            ]);

            $token = $user->createToken($data['device_name'] ?? 'mobile-parent')->plainTextToken;

            $this->auditLog->record($user->id, 'auth.parent_registered', 'users', $user->id, null, [
                'parent_profile_id' => $parentProfile->id,
            ], $request);

            return [
                'token' => $token,
                'user' => $user->load(['roles', 'parentProfile.students.schoolClass']),
            ];
        });
    }

    public function createStudentProfile(User $parentUser, array $data, Request $request = null)
    {
        return DB::transaction(function () use ($parentUser, $data, $request) {
            $parentProfile = $parentUser->parentProfile;
            if (!$parentProfile) {
                $parentProfile = ParentProfile::create([
                    'user_id' => $parentUser->id,
                    'display_name' => $parentUser->name,
                    'preferred_language' => $data['preferred_language'] ?? 'en',
                    'consent_accepted_at' => now(),
                ]);
            }

            $studentUser = User::create([
                'name' => $data['display_name'],
                'username' => 'kid_' . strtolower(Str::random(10)),
                'email' => null,
                'primary_role' => User::ROLE_STUDENT,
                'is_active' => true,
                'password' => null,
            ]);

            $studentRole = Role::where('slug', User::ROLE_STUDENT)->first();
            if ($studentRole) {
                $studentUser->roles()->attach($studentRole->id, ['assigned_by' => $parentUser->id]);
            }

            $studentProfile = StudentProfile::create([
                'user_id' => $studentUser->id,
                'parent_profile_id' => $parentProfile->id,
                'class_id' => (int) $data['class_id'],
                'display_name' => $data['display_name'],
                'avatar_key' => $data['avatar_key'] ?? 'milo_explorer',
                'preferred_language' => $data['preferred_language'] ?? 'en',
                'last_active_at' => now(),
            ]);

            $this->auditLog->record($parentUser->id, 'student_profile.created', 'student_profiles', $studentProfile->id, null, [
                'class_id' => $studentProfile->class_id,
                'preferred_language' => $studentProfile->preferred_language,
            ], $request);

            return $studentProfile->load('schoolClass');
        });
    }

    public function issueStudentToken(User $parentUser, StudentProfile $studentProfile, $deviceName = 'mobile-student')
    {
        $parentProfile = $parentUser->parentProfile;
        if (!$parentProfile || (int) $studentProfile->parent_profile_id !== (int) $parentProfile->id) {
            throw ValidationException::withMessages([
                'student_profile_id' => ['Student profile does not belong to this parent account.'],
            ]);
        }

        $studentUser = $studentProfile->user;
        if (!$studentUser) {
            throw ValidationException::withMessages([
                'student_profile_id' => ['Student account is not linked.'],
            ]);
        }

        $studentProfile->forceFill(['last_active_at' => now()])->save();
        $token = $studentUser->createToken($deviceName)->plainTextToken;

        return [
            'token' => $token,
            'student_profile' => $studentProfile->load('schoolClass'),
        ];
    }

    public function logout(User $user, Request $request = null)
    {
        if ($user->currentAccessToken()) {
            $user->currentAccessToken()->delete();
        }

        $this->auditLog->record($user->id, 'auth.logout', 'users', $user->id, null, null, $request);
    }
}
