'use client';

import React, { useEffect, useState } from 'react';
import { apiRequest } from '@/lib/api-client';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { ErrorState, LoadingState } from '@/components/ui/StateViews';

interface DashboardStatsResponse {
  totals: {
    total_questions: number;
    published_questions: number;
    approved_questions: number;
    draft_questions: number;
    pending_questions: number;
    rejected_questions: number;
    changes_requested_questions: number;
    total_teachers: number;
    total_students: number;
    total_game_sessions: number;
    latest_release_version: number;
  };
  questions_by_subject: Array<{ id: number; name_en: string; name_hi: string; total_questions: number }>;
  questions_by_class: Array<{ id: number; name_en: string; name_hi: string; total_questions: number }>;
}

export default function AdminOverviewPage() {
  const [stats, setStats] = useState<DashboardStatsResponse | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const load = async () => {
    setLoading(true);
    setError('');
    try {
      const res = await apiRequest<DashboardStatsResponse>('/admin/dashboard/stats');
      setStats(res.data);
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to load dashboard');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    load();
  }, []);

  return (
    <DashboardShell role="admin" title="Overview Dashboard" subtitle="Platform curriculum, approvals, and release status">
      {loading ? (
        <LoadingState label="Loading platform metrics..." />
      ) : error || !stats ? (
        <ErrorState message={error || 'No stats'} onRetry={load} />
      ) : (
        <div className="space-y-6">
          <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-4">
            {[
              ['Total Questions', stats.totals.total_questions, 'text-slate-900'],
              ['Published', stats.totals.published_questions, 'text-emerald-600'],
              ['Drafts', stats.totals.draft_questions, 'text-slate-600'],
              ['Pending Review', stats.totals.pending_questions, 'text-amber-600'],
              ['Rejected', stats.totals.rejected_questions, 'text-rose-600'],
              ['Approved (Unpublished)', stats.totals.approved_questions, 'text-sky-600'],
              ['Teachers', stats.totals.total_teachers, 'text-indigo-600'],
              ['Students', stats.totals.total_students, 'text-violet-600'],
              ['Game Sessions', stats.totals.total_game_sessions, 'text-teal-600'],
              ['Release Version', `v${stats.totals.latest_release_version}`, 'text-indigo-700'],
            ].map(([label, val, color]) => (
              <div key={String(label)} className="bg-white border border-slate-200 rounded-2xl p-4 shadow-sm">
                <p className="text-xs font-medium text-slate-500">{label}</p>
                <p className={`text-2xl font-extrabold mt-1 ${color}`}>{val}</p>
              </div>
            ))}
          </div>

          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
            <div className="bg-white border border-slate-200 rounded-2xl p-5 shadow-sm">
              <h3 className="text-sm font-bold text-slate-900 mb-3">Questions by Subject</h3>
              <div className="space-y-2.5">
                {stats.questions_by_subject.map((s) => (
                  <div key={s.id} className="flex items-center justify-between text-sm">
                    <span className="text-slate-700">
                      {s.name_en} <span className="text-slate-400">({s.name_hi})</span>
                    </span>
                    <span className="font-bold text-slate-900">{s.total_questions}</span>
                  </div>
                ))}
              </div>
            </div>

            <div className="bg-white border border-slate-200 rounded-2xl p-5 shadow-sm">
              <h3 className="text-sm font-bold text-slate-900 mb-3">Questions by Class</h3>
              <div className="grid grid-cols-2 gap-2.5">
                {stats.questions_by_class.map((c) => (
                  <div
                    key={c.id}
                    className="flex items-center justify-between rounded-xl bg-slate-50 px-3 py-2 text-sm"
                  >
                    <span className="text-slate-700">{c.name_en}</span>
                    <span className="font-bold text-indigo-600">{c.total_questions}</span>
                  </div>
                ))}
              </div>
            </div>
          </div>
        </div>
      )}
    </DashboardShell>
  );
}
