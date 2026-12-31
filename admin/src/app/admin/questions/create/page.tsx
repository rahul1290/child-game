'use client';

import { useRouter } from 'next/navigation';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { QuestionForm } from '@/components/questions/QuestionForm';

export default function AdminCreateQuestionPage() {
  const router = useRouter();
  return (
    <DashboardShell role="admin" title="Create Question" subtitle="Create bilingual standard curriculum questions">
      <QuestionForm onSaved={(q) => router.push(`/admin/questions/view?id=${q.id}`)} />
    </DashboardShell>
  );
}
