'use client';

import React, { useEffect, useState } from 'react';
import { Rocket } from 'lucide-react';
import { apiRequest } from '@/lib/api-client';
import { AppRelease } from '@/types/api';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { ErrorState, LoadingState } from '@/components/ui/StateViews';

export default function AdminPublishingPage() {
  const [releases, setReleases] = useState<AppRelease[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [notes, setNotes] = useState('');
  const [publishing, setPublishing] = useState(false);

  const load = async () => {
    setLoading(true);
    try {
      const res = await apiRequest<AppRelease[]>('/admin/releases');
      setReleases(res.data);
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to load releases');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    load();
  }, []);

  const handlePublish = async (e: React.FormEvent) => {
    e.preventDefault();
    setPublishing(true);
    try {
      const res = await apiRequest<AppRelease>('/admin/releases/publish', {
        method: 'POST',
        body: JSON.stringify({ release_notes: notes || undefined }),
      });
      setNotes('');
      alert(`Published Release v${res.data.version_number}!`);
      load();
    } catch (err: unknown) {
      alert(err instanceof Error ? err.message : 'No approved questions ready to publish');
    } finally {
      setPublishing(false);
    }
  };

  return (
    <DashboardShell role="admin" title="Publishing Management" subtitle="Publish approved questions and tombstones into versioned mobile sync releases">
      <div className="space-y-6">
        <form onSubmit={handlePublish} className="bg-white border border-slate-200 rounded-2xl p-5 flex flex-wrap gap-3 items-center shadow-sm">
          <input
            type="text"
            value={notes}
            onChange={(e) => setNotes(e.target.value)}
            placeholder="Release notes (e.g., Added Class 2 interactive counting questions)"
            className="flex-1 min-w-[260px] rounded-xl border border-slate-300 px-3 py-2 text-sm"
          />
          <button
            type="submit"
            disabled={publishing}
            className="inline-flex items-center gap-2 px-5 py-2 rounded-xl bg-indigo-600 hover:bg-indigo-700 text-white text-sm font-semibold disabled:opacity-50"
          >
            <Rocket className="h-4 w-4" />
            {publishing ? 'Publishing...' : 'Publish Approved Changes'}
          </button>
        </form>

        {loading ? (
          <LoadingState />
        ) : error ? (
          <ErrorState message={error} onRetry={load} />
        ) : (
          <div className="bg-white border border-slate-200 rounded-2xl overflow-hidden shadow-sm">
            <table className="w-full text-left text-sm">
              <thead className="bg-slate-50 border-b border-slate-200 text-xs uppercase text-slate-500">
                <tr>
                  <th className="px-4 py-3">Version</th>
                  <th className="px-4 py-3">Notes</th>
                  <th className="px-4 py-3">Questions</th>
                  <th className="px-4 py-3">Assets</th>
                  <th className="px-4 py-3">Checksum</th>
                  <th className="px-4 py-3">Published</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {releases.map((r) => (
                  <tr key={r.id}>
                    <td className="px-4 py-3 font-bold text-indigo-700">v{r.version_number}</td>
                    <td className="px-4 py-3 text-slate-700">{r.release_notes || '—'}</td>
                    <td className="px-4 py-3">{r.release_questions_count ?? 0}</td>
                    <td className="px-4 py-3">{r.release_assets_count ?? 0}</td>
                    <td className="px-4 py-3 font-mono text-xs text-slate-500">{r.manifest_checksum?.slice(0, 14)}...</td>
                    <td className="px-4 py-3 text-xs text-slate-500">
                      {r.published_at ? new Date(r.published_at).toLocaleString() : '—'}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </DashboardShell>
  );
}
