'use client';

import React, { Suspense } from 'react';
import { useSearchParams } from 'next/navigation';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { VisualQuestionEditor } from '@/components/editor/VisualQuestionEditor';
import { LoadingState } from '@/components/ui/StateViews';

function TeacherEditorInner() {
  const searchParams = useSearchParams();
  const qId = searchParams.get('questionId');
  return (
    <DashboardShell
      role="teacher"
      title={qId ? `Edit Interactive Question #${qId}` : 'Visual Question Editor'}
      subtitle="Build interactive games visually and submit for admin approval"
    >
      <VisualQuestionEditor initialQuestionId={qId ? Number(qId) : undefined} />
    </DashboardShell>
  );
}

export default function TeacherVisualEditorPage() {
  return (
    <Suspense fallback={<LoadingState />}>
      <TeacherEditorInner />
    </Suspense>
  );
}
