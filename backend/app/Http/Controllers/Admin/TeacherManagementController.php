<?php

namespace App\Http\Controllers\Admin;

use App\Helpers\ApiResponse;
use App\Http\Controllers\Controller;
use App\Models\Role;
use App\Models\User;
use App\Services\AuditLogService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class TeacherManagementController extends Controller
{
    /** @var AuditLogService */
    protected $auditLog;

    public function __construct(AuditLogService $auditLog)
    {
        $this->auditLog = $auditLog;
    }

    public function index(Request $request)
    {
        $perPage = min(50, max(1, (int) $request->input('per_page', 15)));
        $query = User::query()
            ->where('primary_role', User::ROLE_TEACHER)
            ->withCount('questions')
            ->orderByDesc('created_at');

        if ($request->filled('search')) {
            $term = '%' . $request->input('search') . '%';
            $query->where(function ($q) use ($term) {
                $q->where('name', 'like', $term)
                    ->orWhere('email', 'like', $term);
            });
        }

        $paginator = $query->paginate($perPage);

        return ApiResponse::paginated($paginator, null, 'Teachers retrieved.');
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|min:2|max:120',
            'email' => 'required|email|max:160|unique:users,email',
            'password' => 'required|string|min:8',
            'is_active' => 'nullable|boolean',
        ]);

        $teacher = DB::transaction(function () use ($validated, $request) {
            $user = User::create([
                'name' => $validated['name'],
                'email' => $validated['email'],
                'primary_role' => User::ROLE_TEACHER,
                'is_active' => array_key_exists('is_active', $validated) ? (bool) $validated['is_active'] : true,
                'password' => Hash::make($validated['password']),
            ]);

            $role = Role::where('slug', User::ROLE_TEACHER)->first();
            if ($role) {
                $user->roles()->attach($role->id, ['assigned_by' => $request->user()->id]);
            }

            $this->auditLog->record($request->user()->id, 'teacher.created', 'users', $user->id, null, [
                'email' => $user->email,
            ], $request);

            return $user->load('roles');
        });

        return ApiResponse::success($teacher, 'Teacher created.', 201);
    }

    public function updateStatus(Request $request, User $teacher)
    {
        if (!$teacher->isTeacher()) {
            return ApiResponse::error('User is not a teacher.', 422);
        }

        $validated = $request->validate([
            'is_active' => 'required|boolean',
        ]);

        $old = ['is_active' => $teacher->is_active];
        $teacher->update(['is_active' => (bool) $validated['is_active']]);

        $this->auditLog->record(
            $request->user()->id,
            'teacher.status_updated',
            'users',
            $teacher->id,
            $old,
            ['is_active' => $teacher->is_active],
            $request
        );

        return ApiResponse::success($teacher, 'Teacher status updated.');
    }
}
