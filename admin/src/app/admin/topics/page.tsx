'use client';

import React, { useCallback, useEffect, useState } from 'react';
import { apiRequest, buildQuery } from '@/lib/api-client';
import { SchoolClass, Subject, Topic } from '@/types/api';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { LoadingState, ErrorState } from '@/components/ui/StateViews';

export default function AdminTopicsPage() {
  const [topics, setTopics] = useState<Topic[]>([]);
  const [classes, setClasses] = useState<SchoolClass[]>([]);
  const [subjects, setSubjects] = useState<Subject[]>([]);
  const [filterClass, setFilterClass] = useState('');
  const [filterSubject, setFilterSubject] = useState('');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const [newClassId, setNewClassId] = useState(1);
  const [newSubjectId, setNewSubjectId] = useState(1);
  const [code, setCode] = useState('');
  const [nameEn, setNameEn] = useState('');
  const [nameHi, setNameHi] = useState('');

  useEffect(() => {
    Promise.all([apiRequest<SchoolClass[]>('/classes'), apiRequest<Subject[]>('/subjects')]).then(([c, s]) => {
      setClasses(c.data);
      setSubjects(s.data);
      if (c.data[0]) setNewClassId(c.data[0].id);
      if (s.data[0]) setNewSubjectId(s.data[0].id);
    });
  }, []);

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const qs = buildQuery({ class_id: filterClass, subject_id: filterSubject });
      const res = await apiRequest<Topic[]>(`/topics${qs}`);
      setTopics(res.data);
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to load topics');
    } finally {
      setLoading(false);
    }
  }, [filterClass, filterSubject]);

  useEffect(() => {
    load();
  }, [load]);

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      await apiRequest('/admin/topics', {
        method: 'POST',
        body: JSON.stringify({
          class_id: newClassId,
          subject_id: newSubjectId,
          code,
          name_en: nameEn,
          name_hi: nameHi,
        }),
      });
      setCode('');
      setNameEn('');
      setNameHi('');
      load();
    } catch (err: unknown) {
      alert(err instanceof Error ? err.message : 'Failed to create topic');
    }
  };

  return (
    <DashboardShell role="admin" title="Topics Management" subtitle="Organize curriculum topics per class and subject">
      <div className="space-y-4">
        <form onSubmit={handleCreate} className="bg-white border border-slate-200 rounded-2xl p-4 grid grid-cols-1 sm:grid-cols-6 gap-2 items-end">
          <select value={newClassId} onChange={(e) => setNewClassId(Number(e.target.value))} className="rounded-xl border border-slate-300 px-3 py-2 text-sm">
            {classes.map((c) => <option key={c.id} value={c.id}>{c.name_en}</option>)}
          </select>
          <select value={newSubjectId} onChange={(e) => setNewSubjectId(Number(e.target.value))} className="rounded-xl border border-slate-300 px-3 py-2 text-sm">
            {subjects.map((s) => <option key={s.id} value={s.id}>{s.name_en}</option>)}
          </select>
          <input type="text" required value={code} onChange={(e) => setCode(e.target.value)} placeholder="topic_code" className="rounded-xl border border-slate-300 px-3 py-2 text-sm" />
          <input type="text" required value={nameEn} onChange={(e) => setNameEn(e.target.value)} placeholder="Topic (EN)" className="rounded-xl border border-slate-300 px-3 py-2 text-sm" />
          <input type="text" required value={nameHi} onChange={(e) => setNameHi(e.target.value)} placeholder="विषय (HI)" className="rounded-xl border border-slate-300 px-3 py-2 text-sm" />
          <button type="submit" className="px-4 py-2 rounded-xl bg-indigo-600 text-white text-sm font-semibold">Add Topic</button>
        </form>

        <div className="flex gap-3">
          <select value={filterClass} onChange={(e) => setFilterClass(e.target.value)} className="rounded-xl border border-slate-300 bg-white px-3 py-2 text-sm">
            <option value="">All Classes</option>
            {classes.map((c) => <option key={c.id} value={c.id}>{c.name_en}</option>)}
          </select>
          <select value={filterSubject} onChange={(e) => setFilterSubject(e.target.value)} className="rounded-xl border border-slate-300 bg-white px-3 py-2 text-sm">
            <option value="">All Subjects</option>
            {subjects.map((s) => <option key={s.id} value={s.id}>{s.name_en}</option>)}
          </select>
        </div>

        {loading ? (
          <LoadingState />
        ) : error ? (
          <ErrorState message={error} onRetry={load} />
        ) : (
          <div className="bg-white border border-slate-200 rounded-2xl overflow-hidden">
            <table className="w-full text-left text-sm">
              <thead className="bg-slate-50 border-b border-slate-200 text-xs uppercase text-slate-500">
                <tr>
                  <th className="px-4 py-3">Class</th>
                  <th className="px-4 py-3">Subject</th>
                  <th className="px-4 py-3">Topic (EN)</th>
                  <th className="px-4 py-3">Topic (HI)</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {topics.map((t) => (
                  <tr key={t.id}>
                    <td className="px-4 py-2.5 text-slate-600">{t.school_class?.name_en}</td>
                    <td className="px-4 py-2.5 text-slate-600">{t.subject?.name_en}</td>
                    <td className="px-4 py-2.5 font-medium text-slate-900">{t.name_en}</td>
                    <td className="px-4 py-2.5 text-slate-700">{t.name_hi}</td>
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
