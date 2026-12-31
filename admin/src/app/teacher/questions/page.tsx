'use client';

import { DashboardShell } from '@/components/ui/DashboardShell';
import { QuestionBankView } from '@/components/questions/QuestionBankView';

export default function TeacherQuestionsPage() {
  return (
    <DashboardShell role="teacher" title="My Questions" subtitle="Manage your draft, submitted, and published questions">
      <QuestionBankView basePath="/teacher" />
    </DashboardShell>
  );
}
