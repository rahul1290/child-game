'use client';

import React, { useEffect, useState } from 'react';
import Link from 'next/link';
import { CheckCircle2, Eye, MessageSquareWarning, XCircle } from 'lucide-react';
import { apiRequest } from '@/lib/api-client';
import { Question } from '@/types/api';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { EmptyState, ErrorState, LoadingState } from '@/components/ui/StateViews';

export default function AdminApprovalsPage() {
  const [items, setItems] = useState<Question[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [commentsMap, setCommentsMap] = useState<Record<number, string>>({});

  const load = async () => {
    setLoading(true);
    setError('');
    try {
      const res = await apiRequest<Question[]>('/reviews/pending');
      setItems(res.data);
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to load pending queue');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    load();
  }, []);

  const act = async (id: number, action: 'approve' | 'reject' | 'request-changes') => {
    const comments = commentsMap[id] || '';
    if (action !== 'approve' && comments.trim().length < 3) {
      alert('Please enter review feedback comments before rejecting or requesting changes.');
      return;
    }
    try {
      await apiRequest(`/questions/${id}/${action}`, {
        method: 'POST',
        body: JSON.stringify({ comments }),
      });
      load();
    } catch (e: unknown) {
      alert(e instanceof Error ? e.message : 'Action failed');
    }
  };

  return (
    <DashboardShell role="admin" title="Pending Approvals" subtitle="Review teacher submissions before publishing">
      {loading ? (
        <LoadingState label="Loading pending submissions..." />
      ) : error ? (
        <ErrorState message={error} onRetry={load} />
      ) : items.length === 0 ? (
        <EmptyState
          title="No pending submissions"
          description="All teacher submissions have been reviewed."
        />
      ) : (
        <div className="space-y-4">
          {items.map((q) => {
            const en = q.translations?.find((t) => t.language_code === 'en')?.question_text || '';
            const hi = q.translations?.find((t) => t.language_code === 'hi')?.question_text || '';
            return (
              <div key={q.id} className="bg-white border border-slate-200 rounded-2xl p-5 shadow-sm space-y-3">
                <div className="flex flex-wrap items-start justify-between gap-4">
                  <div>
                    <span className="text-xs font-bold uppercase text-indigo-600">
                      #{q.id} • {q.school_class?.name_en} • {q.subject?.name_en} • {q.question_type}
                    </span>
                    <h3 className="text-base font-bold text-slate-900 mt-1">{en}</h3>
                    <p className="text-sm text-slate-600">{hi}</p>
                    <p className="text-xs text-slate-400 mt-1">Submitted by {q.creator?.name}</p>
                  </div>
                  <Link
                    href={`/admin/questions/view?id=${q.id}`}
                    className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl border border-slate-300 text-xs font-semibold hover:bg-slate-50"
                  >
                    <Eye className="h-4 w-4" /> Full Preview
                  </Link>
                </div>

                <div className="flex flex-col sm:flex-row gap-2 pt-2 border-t border-slate-100">
                  <input
                    type="text"
                    value={commentsMap[q.id] || ''}
                    onChange={(e) => setCommentsMap((prev) => ({ ...prev, [q.id]: e.target.value }))}
                    placeholder="Review comment (required for Reject / Request Changes)..."
                    className="flex-1 rounded-xl border border-slate-300 px-3 py-2 text-xs"
                  />
                  <button
                    type="button"
                    onClick={() => act(q.id, 'approve')}
                    className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-700 text-white text-xs font-semibold"
                  >
                    <CheckCircle2 className="h-4 w-4" /> Approve
                  </button>
                  <button
                    type="button"
                    onClick={() => act(q.id, 'request-changes')}
                    className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-amber-500 hover:bg-amber-600 text-white text-xs font-semibold"
                  >
                    <MessageSquareWarning className="h-4 w-4" /> Request Changes
                  </button>
                  <button
                    type="button"
                    onClick={() => act(q.id, 'reject')}
                    className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-rose-600 hover:bg-rose-700 text-white text-xs font-semibold"
                  >
                    <XCircle className="h-4 w-4" /> Reject
                  </button>
                </div>
              </div>
            );
          })}
        </div>
      )}
    </DashboardShell>
  );
}
