'use client';

import React, { useEffect, useState } from 'react';
import Link from 'next/link';
import { Palette, Plus } from 'lucide-react';
import { apiRequest } from '@/lib/api-client';
import { Question } from '@/types/api';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { ErrorState, LoadingState } from '@/components/ui/StateViews';
import { StatusBadge } from '@/components/ui/StatusBadge';

interface TeacherStats {
  totals: {
    total: number;
    draft: number;
    pending: number;
    approved: number;
    published: number;
    rejected: number;
    changes_requested: number;
  };
  recent_feedback: Question[];
}

export default function TeacherDashboardPage() {
  const [stats, setStats] = useState<TeacherStats | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const load = async () => {
    setLoading(true);
    try {
      const res = await apiRequest<TeacherStats>('/teacher/stats');
      setStats(res.data);
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to load teacher stats');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    load();
  }, []);

  return (
    <DashboardShell
      role="teacher"
      title="Teacher Dashboard"
      subtitle="Create bilingual questions, build interactive games, and track approval status"
      actions={
        <div className="flex gap-2">
          <Link href="/teacher/editor" className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-indigo-600 text-white text-xs font-semibold">
            <Palette className="h-4 w-4" /> Visual Editor
          </Link>
          <Link href="/teacher/questions/create" className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-slate-800 text-white text-xs font-semibold">
            <Plus className="h-4 w-4" /> Standard Question
          </Link>
        </div>
      }
    >
      {loading ? (
        <LoadingState />
      ) : error || !stats ? (
        <ErrorState message={error || 'No stats'} onRetry={load} />
      ) : (
        <div className="space-y-6">
          <div className="grid grid-cols-2 sm:grid-cols-4 lg:grid-cols-7 gap-3">
            {[
              ['My Total', stats.totals.total],
              ['Drafts', stats.totals.draft],
              ['Pending', stats.totals.pending],
              ['Approved', stats.totals.approved],
              ['Published', stats.totals.published],
              ['Rejected', stats.totals.rejected],
              ['Revisions', stats.totals.changes_requested],
            ].map(([label, val]) => (
              <div key={String(label)} className="bg-white border border-slate-200 rounded-2xl p-4 shadow-sm">
                <p className="text-xs text-slate-500">{label}</p>
                <p className="text-2xl font-extrabold text-slate-900 mt-1">{val}</p>
              </div>
            ))}
          </div>

          <div className="bg-white border border-slate-200 rounded-2xl p-5 shadow-sm">
            <h3 className="text-sm font-bold text-slate-900 mb-3">Recent Admin Review Feedback</h3>
            {stats.recent_feedback.length === 0 ? (
              <p className="text-sm text-slate-500">No review feedback yet. Submit a draft question to get started!</p>
            ) : (
              <div className="space-y-3">
                {stats.recent_feedback.map((q) => {
                  const en = q.translations?.find((t) => t.language_code === 'en')?.question_text || `#${q.id}`;
                  const comment = q.reviews?.[0]?.comments;
                  return (
                    <Link
                      key={q.id}
                      href={`/teacher/questions/view?id=${q.id}&mode=edit`}
                      className="block rounded-xl border border-slate-200 p-3 hover:border-indigo-400 transition"
                    >
                      <div className="flex items-center justify-between">
                        <span className="font-semibold text-sm text-slate-900">{en}</span>
                        <StatusBadge status={q.status} />
                      </div>
                      {comment && <p className="text-xs text-amber-700 mt-1">Admin comment: {comment}</p>}
                    </Link>
                  );
                })}
              </div>
            )}
          </div>
        </div>
      )}
    </DashboardShell>
  );
}
