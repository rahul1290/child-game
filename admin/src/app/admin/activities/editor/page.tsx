'use client';

import React, { Suspense } from 'react';
import { useSearchParams } from 'next/navigation';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { VisualActivityEditor } from '@/components/activities/VisualActivityEditor';
import { LoadingState } from '@/components/ui/StateViews';

function EditorInner() {
  const params = useSearchParams();
  const rawId = params.get('id');
  const activityId = rawId ? Number(rawId) : null;
  return <VisualActivityEditor role="admin" activityId={activityId} />;
}

export default function AdminActivityEditorPage() {
  return (
    <DashboardShell
      role="admin"
      title="Visual Toddler Activity Editor"
      subtitle="Build coloring, counting, shape, animal sound, and puzzle activities without coding"
    >
      <Suspense fallback={<LoadingState label="Loading editor..." />}>
        <EditorInner />
      </Suspense>
    </DashboardShell>
  );
}
