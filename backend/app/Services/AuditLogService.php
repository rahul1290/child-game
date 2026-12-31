<?php

namespace App\Services;

use App\Models\AuditLog;
use Illuminate\Http\Request;

class AuditLogService
{
    /**
     * Record an audit log entry.
     *
     * @param int|null $userId
     * @param string $action
     * @param string|null $entityType
     * @param int|null $entityId
     * @param array|null $oldValues
     * @param array|null $newValues
     * @param Request|null $request
     * @return AuditLog
     */
    public function record(
        $userId,
        $action,
        $entityType = null,
        $entityId = null,
        $oldValues = null,
        $newValues = null,
        Request $request = null
    ) {
        return AuditLog::create([
            'user_id' => $userId,
            'action' => $action,
            'entity_type' => $entityType,
            'entity_id' => $entityId,
            'old_values' => $oldValues,
            'new_values' => $newValues,
            'ip_address' => $request ? $request->ip() : null,
            'user_agent' => $request ? substr((string) $request->userAgent(), 0, 191) : null,
            'created_at' => now(),
        ]);
    }
}
