'use client';

import React, { useEffect, useState } from 'react';
import Link from 'next/link';
import { CheckCircle2, Edit, Plus, Rocket, Search, Send, Trash2 } from 'lucide-react';
import { apiRequest, buildQuery } from '@/lib/api-client';
import { LearningWorld, QuestionStatus, ToddlerActivity } from '@/types/api';
import { StatusBadge } from '@/components/ui/StatusBadge';
import { EmptyState, ErrorState, LoadingState } from '@/components/ui/StateViews';

export function ActivityBankView({ role }: { role: 'admin' | 'teacher' }) {
  const [activities, setActivities] = useState<ToddlerActivity[]>([]);
  const [worlds, setWorlds] = useState<LearningWorld[]>([]);
  const [worldFilter, setWorldFilter] = useState('');
  const [ageFilter, setAgeFilter] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [search, setSearch] = useState('');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const load = async () => {
    setLoading(true);
    setError('');
    try {
      const q = buildQuery({
        learning_world_id: worldFilter,
        age_group: ageFilter,
        status: statusFilter,
        search,
        per_page: 30,
      });
      const [actRes, wRes] = await Promise.all([
        apiRequest<ToddlerActivity[]>(`/activities${q}`),
        apiRequest<LearningWorld[]>('/learning-worlds'),
      ]);
      setActivities(actRes.data);
      setWorlds(wRes.data);
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to load activities');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    load();
  }, [worldFilter, ageFilter, statusFilter]);

  const handleSubmit = async (id: number) => {
    await apiRequest(`/activities/${id}/submit`, { method: 'POST' });
    load();
  };

  const handleApproveAndPublish = async (id: number) => {
    await apiRequest(`/activities/${id}/approve`, { method: 'POST', body: JSON.stringify({ comments: 'Approved' }) });
    await apiRequest(`/activities/${id}/publish`, { method: 'POST' });
    load();
  };

  const handleDelete = async (id: number) => {
    if (!confirm('Delete this activity?')) return;
    await apiRequest(`/activities/${id}`, { method: 'DELETE' });
    load();
  };

  const baseEditorPath = role === 'admin' ? '/admin/activities/editor' : '/teacher/activities/editor';

  return (
    <div className="space-y-4">
      <div className="bg-white rounded-2xl border border-slate-200 p-4 flex flex-wrap gap-3 items-center justify-between">
        <div className="flex flex-wrap gap-2 items-center">
          <div className="relative">
            <Search className="h-4 w-4 text-slate-400 absolute left-3 top-2.5" />
            <input
              type="text"
              placeholder="Search toddler activities..."
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              onKeyDown={(e) => e.key === 'Enter' && load()}
              className="pl-9 pr-3 py-1.5 rounded-xl border border-slate-300 text-sm"
            />
          </div>
          <select value={worldFilter} onChange={(e) => setWorldFilter(e.target.value)} className="rounded-xl border border-slate-300 px-3 py-1.5 text-sm">
            <option value="">All Worlds</option>
            {worlds.map((w) => (
              <option key={w.id} value={w.id}>{w.name_en}</option>
            ))}
          </select>
          <select value={ageFilter} onChange={(e) => setAgeFilter(e.target.value)} className="rounded-xl border border-slate-300 px-3 py-1.5 text-sm">
            <option value="">All Ages</option>
            <option value="2-3">2–3 Years</option>
            <option value="3-4">3–4 Years</option>
            <option value="4-5">4–5 Years</option>
          </select>
          <select value={statusFilter} onChange={(e) => setStatusFilter(e.target.value)} className="rounded-xl border border-slate-300 px-3 py-1.5 text-sm">
            <option value="">All Statuses</option>
            <option value="draft">Draft</option>
            <option value="pending">Pending</option>
            <option value="approved">Approved</option>
            <option value="published">Published</option>
            <option value="rejected">Rejected</option>
          </select>
        </div>

        <Link
          href={baseEditorPath}
          className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-indigo-600 text-white text-sm font-semibold hover:bg-indigo-700"
        >
          <Plus className="h-4 w-4" /> New Toddler Activity
        </Link>
      </div>

      {loading ? (
        <LoadingState label="Loading toddler activities..." />
      ) : error ? (
        <ErrorState message={error} onRetry={load} />
      ) : activities.length === 0 ? (
        <EmptyState
          title="No activities found"
          description="Create an interactive coloring, counting, shape, animal, or puzzle activity with the Visual Editor."
        />
      ) : (
        <div className="bg-white rounded-2xl border border-slate-200 overflow-hidden shadow-sm">
          <div className="overflow-x-auto">
            <table className="min-w-full divide-y divide-slate-200 text-sm">
              <thead className="bg-slate-50 text-xs uppercase text-slate-500">
                <tr>
                  <th className="px-4 py-3 text-left">Activity</th>
                  <th className="px-4 py-3 text-left">World</th>
                  <th className="px-4 py-3 text-left">Type</th>
                  <th className="px-4 py-3 text-left">Age</th>
                  <th className="px-4 py-3 text-left">Status</th>
                  <th className="px-4 py-3 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {activities.map((a) => {
                  const en = a.translations?.find((t) => t.language_code === 'en');
                  return (
                    <tr key={a.id} className="hover:bg-slate-50">
                      <td className="px-4 py-3">
                        <p className="font-bold text-slate-900">{en?.title || `Activity #${a.id}`}</p>
                        <p className="text-xs text-slate-500 line-clamp-1">{en?.instruction_text}</p>
                      </td>
                      <td className="px-4 py-3 text-xs font-semibold text-slate-700">{a.learning_world?.name_en}</td>
                      <td className="px-4 py-3 text-xs text-indigo-700 font-medium">{a.activity_type?.name_en}</td>
                      <td className="px-4 py-3 text-xs">{a.age_group} yrs</td>
                      <td className="px-4 py-3"><StatusBadge status={a.status as QuestionStatus} /></td>
                      <td className="px-4 py-3 text-right space-x-2 whitespace-nowrap">
                        <Link
                          href={`${baseEditorPath}?id=${a.id}`}
                          className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg border border-slate-200 text-xs font-semibold hover:bg-slate-100"
                        >
                          <Edit className="h-3.5 w-3.5" /> Edit
                        </Link>
                        {a.status === 'draft' && (
                          <button
                            onClick={() => handleSubmit(a.id)}
                            className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-indigo-50 text-indigo-700 text-xs font-semibold"
                          >
                            <Send className="h-3.5 w-3.5" /> Submit
                          </button>
                        )}
                        {role === 'admin' && (a.status === 'pending' || a.status === 'approved') && (
                          <button
                            onClick={() => handleApproveAndPublish(a.id)}
                            className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-emerald-600 text-white text-xs font-semibold"
                          >
                            {a.status === 'pending' ? <CheckCircle2 className="h-3.5 w-3.5" /> : <Rocket className="h-3.5 w-3.5" />}
                            Publish
                          </button>
                        )}
                        {(role === 'admin' || a.status === 'draft') && (
                          <button
                            onClick={() => handleDelete(a.id)}
                            className="inline-flex items-center gap-1 px-2 py-1 rounded-lg text-rose-600 hover:bg-rose-50 text-xs"
                          >
                            <Trash2 className="h-3.5 w-3.5" />
                          </button>
                        )}
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        </div>
      )}
    </div>
  );
}
