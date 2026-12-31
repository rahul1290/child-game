'use client';

import { useRouter } from 'next/navigation';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { QuestionForm } from '@/components/questions/QuestionForm';

export default function TeacherCreateQuestionPage() {
  const router = useRouter();
  return (
    <DashboardShell role="teacher" title="Create Question" subtitle="Author a bilingual standard curriculum question">
      <QuestionForm onSaved={(q) => router.push(`/teacher/questions/view?id=${q.id}`)} />
    </DashboardShell>
  );
}
