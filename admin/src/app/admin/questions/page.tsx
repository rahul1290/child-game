'use client';

import { DashboardShell } from '@/components/ui/DashboardShell';
import { QuestionBankView } from '@/components/questions/QuestionBankView';

export default function AdminQuestionsPage() {
  return (
    <DashboardShell role="admin" title="Question Bank" subtitle="Search, filter, preview, edit, and bulk import questions">
      <QuestionBankView basePath="/admin" />
    </DashboardShell>
  );
}
