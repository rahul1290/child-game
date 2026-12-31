'use client';

import React, { Suspense } from 'react';
import { useSearchParams } from 'next/navigation';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { VisualQuestionEditor } from '@/components/editor/VisualQuestionEditor';
import { LoadingState } from '@/components/ui/StateViews';

function AdminEditorInner() {
  const searchParams = useSearchParams();
  const qId = searchParams.get('questionId');
  return (
    <DashboardShell
      role="admin"
      title={qId ? `Edit Interactive Question #${qId}` : 'Interactive Question Visual Editor'}
      subtitle="Build counting, drag-and-drop, sequence, math blocks, and Milo quiz questions visually"
    >
      <VisualQuestionEditor initialQuestionId={qId ? Number(qId) : undefined} />
    </DashboardShell>
  );
}

export default function AdminVisualEditorPage() {
  return (
    <Suspense fallback={<LoadingState />}>
      <AdminEditorInner />
    </Suspense>
  );
}
