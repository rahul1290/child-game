<?php

namespace App\Http\Middleware;

use App\Helpers\ApiResponse;
use Closure;

class RequireRole
{
    /**
     * Handle an incoming request.
     *
     * @param \Illuminate\Http\Request $request
     * @param \Closure $next
     * @param string ...$roles
     * @return mixed
     */
    public function handle($request, Closure $next, ...$roles)
    {
        $user = $request->user();

        if (!$user) {
            return ApiResponse::error('Unauthenticated.', 401);
        }

        if (!$user->is_active) {
            return ApiResponse::error('Account is inactive.', 403);
        }

        if (!empty($roles) && !$user->hasAnyRole($roles)) {
            return ApiResponse::error('Forbidden: insufficient role permissions.', 403);
        }

        return $next($request);
    }
}
