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
  return <VisualActivityEditor role="teacher" activityId={activityId} />;
}

export default function TeacherActivityEditorPage() {
  return (
    <DashboardShell
      role="teacher"
      title="Visual Toddler Activity Editor"
      subtitle="Create and submit bilingual interactive activities for Milo’s Learning Worlds"
    >
      <Suspense fallback={<LoadingState label="Loading editor..." />}>
        <EditorInner />
      </Suspense>
    </DashboardShell>
  );
}
