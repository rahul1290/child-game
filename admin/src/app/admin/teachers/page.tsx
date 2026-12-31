'use client';

import React, { useEffect, useState } from 'react';
import { apiRequest } from '@/lib/api-client';
import { User } from '@/types/api';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { ErrorState, LoadingState } from '@/components/ui/StateViews';

export default function AdminTeachersPage() {
  const [teachers, setTeachers] = useState<User[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');

  const load = async () => {
    setLoading(true);
    try {
      const res = await apiRequest<User[]>('/admin/teachers');
      setTeachers(res.data);
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to load teachers');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    load();
  }, []);

  const createTeacher = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      await apiRequest('/admin/teachers', {
        method: 'POST',
        body: JSON.stringify({ name, email, password }),
      });
      setName('');
      setEmail('');
      setPassword('');
      load();
    } catch (err: unknown) {
      alert(err instanceof Error ? err.message : 'Failed to create teacher');
    }
  };

  const toggleStatus = async (teacher: User) => {
    try {
      await apiRequest(`/admin/teachers/${teacher.id}/status`, {
        method: 'PATCH',
        body: JSON.stringify({ is_active: !teacher.is_active }),
      });
      load();
    } catch (err: unknown) {
      alert(err instanceof Error ? err.message : 'Failed to update status');
    }
  };

  return (
    <DashboardShell role="admin" title="Teacher Management" subtitle="Manage teacher accounts and permissions">
      <div className="space-y-6">
        <form onSubmit={createTeacher} className="bg-white border border-slate-200 rounded-2xl p-4 grid grid-cols-1 sm:grid-cols-4 gap-3 items-end">
          <input type="text" required value={name} onChange={(e) => setName(e.target.value)} placeholder="Teacher Name" className="rounded-xl border border-slate-300 px-3 py-2 text-sm" />
          <input type="email" required value={email} onChange={(e) => setEmail(e.target.value)} placeholder="teacher@school.local" className="rounded-xl border border-slate-300 px-3 py-2 text-sm" />
          <input type="password" required minLength={8} value={password} onChange={(e) => setPassword(e.target.value)} placeholder="Min 8-char password" className="rounded-xl border border-slate-300 px-3 py-2 text-sm" />
          <button type="submit" className="px-4 py-2 rounded-xl bg-indigo-600 text-white text-sm font-semibold">Add Teacher</button>
        </form>

        {loading ? (
          <LoadingState />
        ) : error ? (
          <ErrorState message={error} onRetry={load} />
        ) : (
          <div className="bg-white border border-slate-200 rounded-2xl overflow-hidden">
            <table className="w-full text-left text-sm">
              <thead className="bg-slate-50 border-b border-slate-200 text-xs uppercase text-slate-500">
                <tr>
                  <th className="px-4 py-3">Name</th>
                  <th className="px-4 py-3">Email</th>
                  <th className="px-4 py-3">Questions</th>
                  <th className="px-4 py-3">Status</th>
                  <th className="px-4 py-3 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {teachers.map((t) => (
                  <tr key={t.id}>
                    <td className="px-4 py-3 font-medium text-slate-900">{t.name}</td>
                    <td className="px-4 py-3 text-slate-600">{t.email}</td>
                    <td className="px-4 py-3 text-slate-600">{t.questions_count ?? 0}</td>
                    <td className="px-4 py-3">
                      <span className={`px-2 py-0.5 rounded-full text-xs font-semibold ${t.is_active ? 'bg-emerald-50 text-emerald-700' : 'bg-rose-50 text-rose-700'}`}>
                        {t.is_active ? 'Active' : 'Inactive'}
                      </span>
                    </td>
                    <td className="px-4 py-3 text-right">
                      <button
                        type="button"
                        onClick={() => toggleStatus(t)}
                        className="px-3 py-1 rounded-lg border border-slate-300 text-xs font-semibold hover:bg-slate-50"
                      >
                        {t.is_active ? 'Deactivate' : 'Activate'}
                      </button>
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
