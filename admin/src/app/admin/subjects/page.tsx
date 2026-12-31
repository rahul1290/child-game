'use client';

import React, { useEffect, useState } from 'react';
import { apiRequest } from '@/lib/api-client';
import { Subject } from '@/types/api';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { LoadingState, ErrorState } from '@/components/ui/StateViews';

export default function AdminSubjectsPage() {
  const [subjects, setSubjects] = useState<Subject[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [code, setCode] = useState('');
  const [nameEn, setNameEn] = useState('');
  const [nameHi, setNameHi] = useState('');

  const load = async () => {
    setLoading(true);
    try {
      const res = await apiRequest<Subject[]>('/subjects?include_inactive=1');
      setSubjects(res.data);
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to load subjects');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    load();
  }, []);

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      await apiRequest('/admin/subjects', {
        method: 'POST',
        body: JSON.stringify({ code, name_en: nameEn, name_hi: nameHi, sort_order: subjects.length + 1 }),
      });
      setCode('');
      setNameEn('');
      setNameHi('');
      load();
    } catch (err: unknown) {
      alert(err instanceof Error ? err.message : 'Failed to add subject');
    }
  };

  return (
    <DashboardShell role="admin" title="Subjects Management" subtitle="Bilingual learning subjects">
      <div className="space-y-6">
        <form onSubmit={handleCreate} className="bg-white border border-slate-200 rounded-2xl p-4 flex flex-wrap gap-3 items-end">
          <label className="text-xs font-semibold text-slate-600">
            Code
            <input type="text" required value={code} onChange={(e) => setCode(e.target.value)} placeholder="art" className="mt-1 block rounded-xl border border-slate-300 px-3 py-2 text-sm" />
          </label>
          <label className="text-xs font-semibold text-slate-600">
            Name (English)
            <input type="text" required value={nameEn} onChange={(e) => setNameEn(e.target.value)} placeholder="Art & Craft" className="mt-1 block rounded-xl border border-slate-300 px-3 py-2 text-sm" />
          </label>
          <label className="text-xs font-semibold text-slate-600">
            Name (Hindi)
            <input type="text" required value={nameHi} onChange={(e) => setNameHi(e.target.value)} placeholder="कला" className="mt-1 block rounded-xl border border-slate-300 px-3 py-2 text-sm" />
          </label>
          <button type="submit" className="px-4 py-2 rounded-xl bg-indigo-600 text-white text-sm font-semibold">Add Subject</button>
        </form>

        {loading ? (
          <LoadingState />
        ) : error ? (
          <ErrorState message={error} onRetry={load} />
        ) : (
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
            {subjects.map((s) => (
              <div key={s.id} className="bg-white border border-slate-200 rounded-2xl p-5 shadow-sm">
                <div className="flex items-center gap-2">
                  <span className="h-3 w-3 rounded-full" style={{ backgroundColor: s.color_hex }} />
                  <span className="text-xs font-bold uppercase text-slate-500">{s.code}</span>
                </div>
                <h3 className="text-lg font-bold text-slate-900 mt-1">{s.name_en}</h3>
                <p className="text-sm text-slate-600">{s.name_hi}</p>
              </div>
            ))}
          </div>
        )}
      </div>
    </DashboardShell>
  );
}
