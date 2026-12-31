import React from 'react';
import { QuestionStatus } from '@/types/api';

const STATUS_STYLES: Record<QuestionStatus, string> = {
  draft: 'bg-slate-100 text-slate-700 border-slate-200',
  pending: 'bg-amber-50 text-amber-700 border-amber-200',
  approved: 'bg-sky-50 text-sky-700 border-sky-200',
  published: 'bg-emerald-50 text-emerald-700 border-emerald-200',
  rejected: 'bg-rose-50 text-rose-700 border-rose-200',
  changes_requested: 'bg-orange-50 text-orange-700 border-orange-200',
  archived: 'bg-zinc-100 text-zinc-600 border-zinc-200',
};

export function StatusBadge({ status }: { status: QuestionStatus }) {
  return (
    <span
      className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium border capitalize ${
        STATUS_STYLES[status] || STATUS_STYLES.draft
      }`}
    >
      {status.replace('_', ' ')}
    </span>
  );
}
