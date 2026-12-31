'use client';

import React, { Suspense } from 'react';
import { useSearchParams } from 'next/navigation';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { QuestionBankView } from '@/components/questions/QuestionBankView';
import { LoadingState } from '@/components/ui/StateViews';

function SubmissionsInner() {
  const searchParams = useSearchParams();
  const status = searchParams.get('status') || 'pending';

  const titles: Record<string, string> = {
    pending: 'Pending Submissions',
    approved: 'Approved Questions',
    rejected: 'Rejected Questions',
    changes_requested: 'Revision Requests',
  };

  return (
    <DashboardShell
      role="teacher"
      title={titles[status] || 'Submissions'}
      subtitle="Review status and admin comments on your submitted questions"
    >
      <QuestionBankView basePath="/teacher" initialStatus={status} />
    </DashboardShell>
  );
}

export default function TeacherSubmissionsPage() {
  return (
    <Suspense fallback={<LoadingState />}>
      <SubmissionsInner />
    </Suspense>
  );
}
