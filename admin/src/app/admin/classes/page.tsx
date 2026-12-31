'use client';

import React, { useEffect, useState } from 'react';
import { apiRequest } from '@/lib/api-client';
import { SchoolClass } from '@/types/api';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { LoadingState, ErrorState } from '@/components/ui/StateViews';

export default function AdminClassesPage() {
  const [classes, setClasses] = useState<SchoolClass[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [grade, setGrade] = useState('');
  const [nameEn, setNameEn] = useState('');
  const [nameHi, setNameHi] = useState('');

  const load = async () => {
    setLoading(true);
    try {
      const res = await apiRequest<SchoolClass[]>('/classes?include_inactive=1');
      setClasses(res.data);
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to load classes');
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
      await apiRequest('/admin/classes', {
        method: 'POST',
        body: JSON.stringify({
          grade_number: Number(grade),
          code: `class_${grade}`,
          name_en: nameEn,
          name_hi: nameHi,
          sort_order: Number(grade),
        }),
      });
      setGrade('');
      setNameEn('');
      setNameHi('');
      load();
    } catch (err: unknown) {
      alert(err instanceof Error ? err.message : 'Error creating class');
    }
  };

  return (
    <DashboardShell role="admin" title="Classes Management" subtitle="Classes 1–8 curriculum grades">
      <div className="space-y-6">
        <form onSubmit={handleCreate} className="bg-white border border-slate-200 rounded-2xl p-4 flex flex-wrap gap-3 items-end">
          <label className="text-xs font-semibold text-slate-600">
            Grade #
            <input
              type="number"
              required
              min={1}
              max={12}
              value={grade}
              onChange={(e) => setGrade(e.target.value)}
              className="mt-1 block w-24 rounded-xl border border-slate-300 px-3 py-2 text-sm"
            />
          </label>
          <label className="text-xs font-semibold text-slate-600">
            Name (English)
            <input
              type="text"
              required
              value={nameEn}
              onChange={(e) => setNameEn(e.target.value)}
              placeholder="Class 9"
              className="mt-1 block rounded-xl border border-slate-300 px-3 py-2 text-sm"
            />
          </label>
          <label className="text-xs font-semibold text-slate-600">
            Name (Hindi)
            <input
              type="text"
              required
              value={nameHi}
              onChange={(e) => setNameHi(e.target.value)}
              placeholder="कक्षा 9"
              className="mt-1 block rounded-xl border border-slate-300 px-3 py-2 text-sm"
            />
          </label>
          <button type="submit" className="px-4 py-2 rounded-xl bg-indigo-600 text-white text-sm font-semibold">
            Add Class
          </button>
        </form>

        {loading ? (
          <LoadingState />
        ) : error ? (
          <ErrorState message={error} onRetry={load} />
        ) : (
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
            {classes.map((c) => (
              <div key={c.id} className="bg-white border border-slate-200 rounded-2xl p-4 shadow-sm">
                <div className="flex items-center justify-between">
                  <span className="text-xs font-bold text-indigo-600 uppercase">{c.code}</span>
                  <span className="text-xs text-emerald-600 font-semibold">{c.is_active ? 'Active' : 'Inactive'}</span>
                </div>
                <h3 className="text-base font-bold text-slate-900 mt-1">{c.name_en}</h3>
                <p className="text-sm text-slate-600">{c.name_hi}</p>
              </div>
            ))}
          </div>
        )}
      </div>
    </DashboardShell>
  );
}
