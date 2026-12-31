'use client';

import React, { useEffect, useState } from 'react';
import { apiRequest } from '@/lib/api-client';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { ErrorState, LoadingState } from '@/components/ui/StateViews';

interface AnalyticsData {
  summary: {
    total_sessions: number;
    total_questions_answered: number;
    total_correct: number;
    total_stars_awarded: number;
    offline_sessions: number;
  };
  subject_mastery: Array<{ code: string; name_en: string; avg_mastery: number; attempts: number }>;
  top_students: Array<{ id: number; display_name: string; stars_total: number; xp_total: number }>;
}

export default function AdminAnalyticsPage() {
  const [data, setData] = useState<AnalyticsData | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const load = async () => {
    setLoading(true);
    try {
      const res = await apiRequest<AnalyticsData>('/admin/analytics');
      setData(res.data);
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to load analytics');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    load();
  }, []);

  return (
    <DashboardShell role="admin" title="Reports & Analytics" subtitle="Student engagement, offline syncs, and subject mastery">
      {loading ? (
        <LoadingState />
      ) : error || !data ? (
        <ErrorState message={error || 'No data'} onRetry={load} />
      ) : (
        <div className="space-y-6">
          <div className="grid grid-cols-2 sm:grid-cols-5 gap-4">
            {[
              ['Total Sessions', data.summary?.total_sessions ?? 0],
              ['Offline Sessions', data.summary?.offline_sessions ?? 0],
              ['Answers Recorded', data.summary?.total_questions_answered ?? 0],
              ['Correct Answers', data.summary?.total_correct ?? 0],
              ['Stars Awarded', data.summary?.total_stars_awarded ?? 0],
            ].map(([label, val]) => (
              <div key={String(label)} className="bg-white border border-slate-200 rounded-2xl p-4">
                <p className="text-xs text-slate-500">{label}</p>
                <p className="text-2xl font-extrabold text-slate-900 mt-1">{val}</p>
              </div>
            ))}
          </div>

          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
            <div className="bg-white border border-slate-200 rounded-2xl p-5">
              <h3 className="text-sm font-bold text-slate-900 mb-3">Subject Mastery</h3>
              {data.subject_mastery.length === 0 ? (
                <p className="text-xs text-slate-500">No gameplay sessions recorded yet.</p>
              ) : (
                <div className="space-y-2">
                  {data.subject_mastery.map((s) => (
                    <div key={s.code} className="flex justify-between text-sm">
                      <span>{s.name_en} ({s.attempts} attempts)</span>
                      <span className="font-bold text-indigo-600">{Number(s.avg_mastery).toFixed(1)}%</span>
                    </div>
                  ))}
                </div>
              )}
            </div>

            <div className="bg-white border border-slate-200 rounded-2xl p-5">
              <h3 className="text-sm font-bold text-slate-900 mb-3">Top Explorers</h3>
              {data.top_students.length === 0 ? (
                <p className="text-xs text-slate-500">No student profiles yet.</p>
              ) : (
                <div className="space-y-2">
                  {data.top_students.map((st) => (
                    <div key={st.id} className="flex justify-between text-sm">
                      <span className="font-medium">{st.display_name}</span>
                      <span className="font-bold text-amber-600">⭐ {st.stars_total} ({st.xp_total} XP)</span>
                    </div>
                  ))}
                </div>
              )}
            </div>
          </div>
        </div>
      )}
    </DashboardShell>
  );
}
