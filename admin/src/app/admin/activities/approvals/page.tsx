'use client';

import React, { useEffect, useState } from 'react';
import { CheckCircle2, MessageSquareWarning, Rocket, XCircle } from 'lucide-react';
import { apiRequest } from '@/lib/api-client';
import { ToddlerActivity } from '@/types/api';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { EmptyState, ErrorState, LoadingState } from '@/components/ui/StateViews';

export default function AdminActivityApprovalsPage() {
  const [items, setItems] = useState<ToddlerActivity[]>([]);
  const [commentsMap, setCommentsMap] = useState<Record<number, string>>({});
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const load = async () => {
    setLoading(true);
    try {
      const res = await apiRequest<ToddlerActivity[]>('/activity-reviews/pending');
      setItems(res.data);
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to load pending activities');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    load();
  }, []);

  const act = async (id: number, action: 'approve' | 'reject' | 'request-changes' | 'publish') => {
    const comment = commentsMap[id] || (action === 'approve' ? 'Great toddler activity!' : 'Please review instructions');
    if (action === 'publish') {
      await apiRequest(`/activities/${id}/approve`, { method: 'POST', body: JSON.stringify({ comments: comment }) });
      await apiRequest(`/activities/${id}/publish`, { method: 'POST' });
    } else {
      await apiRequest(`/activities/${id}/${action}`, { method: 'POST', body: JSON.stringify({ comments: comment }) });
    }
    load();
  };

  return (
    <DashboardShell
      role="admin"
      title="Pending Activity Approvals"
      subtitle="Mandatory admin review before toddler activities publish to students"
    >
      {loading ? (
        <LoadingState label="Loading pending activities..." />
      ) : error ? (
        <ErrorState message={error} onRetry={load} />
      ) : items.length === 0 ? (
        <EmptyState
          title="No pending toddler activities"
          description="Teacher activity submissions waiting for review will appear here."
        />
      ) : (
        <div className="space-y-4">
          {items.map((item) => {
            const en = item.translations?.find((t) => t.language_code === 'en');
            const hi = item.translations?.find((t) => t.language_code === 'hi');
            return (
              <div key={item.id} className="bg-white border border-slate-200 rounded-2xl p-5 space-y-3 shadow-sm">
                <div className="flex flex-wrap justify-between items-start gap-2">
                  <div>
                    <h3 className="text-base font-bold text-slate-900">{en?.title || `Activity #${item.id}`}</h3>
                    <p className="text-xs text-slate-500">
                      {item.learning_world?.name_en} • {item.activity_type?.name_en} • Ages {item.age_group} • Created by {item.creator?.name || 'Teacher'}
                    </p>
                  </div>
                </div>
                <div className="grid grid-cols-1 md:grid-cols-2 gap-3 text-xs bg-slate-50 p-3 rounded-xl">
                  <div>
                    <span className="font-bold text-indigo-600">English:</span> {en?.instruction_text}
                  </div>
                  <div>
                    <span className="font-bold text-orange-600">Hindi:</span> {hi?.instruction_text}
                  </div>
                </div>
                <input
                  type="text"
                  placeholder="Optional admin feedback or revision note..."
                  value={commentsMap[item.id] || ''}
                  onChange={(e) => setCommentsMap((prev) => ({ ...prev, [item.id]: e.target.value }))}
                  className="w-full rounded-xl border border-slate-300 px-3 py-2 text-xs"
                />
                <div className="flex flex-wrap gap-2">
                  <button onClick={() => act(item.id, 'publish')} className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-emerald-600 text-white text-xs font-bold">
                    <Rocket className="h-3.5 w-3.5" /> Approve &amp; Publish
                  </button>
                  <button onClick={() => act(item.id, 'approve')} className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-indigo-600 text-white text-xs font-bold">
                    <CheckCircle2 className="h-3.5 w-3.5" /> Approve Only
                  </button>
                  <button onClick={() => act(item.id, 'request-changes')} className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-amber-500 text-white text-xs font-bold">
                    <MessageSquareWarning className="h-3.5 w-3.5" /> Request Revision
                  </button>
                  <button onClick={() => act(item.id, 'reject')} className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-rose-600 text-white text-xs font-bold">
                    <XCircle className="h-3.5 w-3.5" /> Reject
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
