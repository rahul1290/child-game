<?php

namespace App\Http\Controllers;

use App\Helpers\ApiResponse;
use App\Http\Requests\Auth\LoginRequest;
use App\Http\Requests\Auth\ParentRegisterRequest;
use App\Http\Requests\Auth\StudentProfileRequest;
use App\Models\StudentProfile;
use App\Services\AuthService;
use Illuminate\Http\Request;

class AuthController extends Controller
{
    /** @var AuthService */
    protected $authService;

    public function __construct(AuthService $authService)
    {
        $this->authService = $authService;
    }

    public function login(LoginRequest $request)
    {
        $result = $this->authService->login($request->validated(), $request);

        return ApiResponse::success($result, 'Login successful.');
    }

    public function registerParent(ParentRegisterRequest $request)
    {
        $result = $this->authService->registerParent($request->validated(), $request);

        return ApiResponse::success($result, 'Parent account created.', 201);
    }

    public function me(Request $request)
    {
        $user = $request->user()->load([
            'roles',
            'parentProfile.students.schoolClass',
            'studentProfile.schoolClass',
        ]);

        return ApiResponse::success($user, 'Authenticated user profile.');
    }

    public function createStudentProfile(StudentProfileRequest $request)
    {
        $studentProfile = $this->authService->createStudentProfile(
            $request->user(),
            $request->validated(),
            $request
        );

        return ApiResponse::success($studentProfile, 'Student profile created.', 201);
    }

    public function issueStudentToken(Request $request, StudentProfile $studentProfile)
    {
        $this->authorize('view', $studentProfile);

        $result = $this->authService->issueStudentToken(
            $request->user(),
            $studentProfile,
            $request->input('device_name', 'mobile-student')
        );

        return ApiResponse::success($result, 'Student session token issued.');
    }

    public function logout(Request $request)
    {
        $this->authService->logout($request->user(), $request);

        return ApiResponse::success(null, 'Logged out successfully.');
    }
}
