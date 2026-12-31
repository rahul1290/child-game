'use client';

import React, { useCallback, useEffect, useState } from 'react';
import Link from 'next/link';
import { Eye, Pencil, Plus, Search, Send, Trash2, Upload } from 'lucide-react';
import { apiRequest, buildQuery } from '@/lib/api-client';
import { Question, SchoolClass, Subject } from '@/types/api';
import { EmptyState, ErrorState, LoadingState } from '@/components/ui/StateViews';
import { StatusBadge } from '@/components/ui/StatusBadge';

export function QuestionBankView({
  basePath,
  initialStatus = '',
}: {
  basePath: '/admin' | '/teacher';
  initialStatus?: string;
}) {
  const [questions, setQuestions] = useState<Question[]>([]);
  const [classes, setClasses] = useState<SchoolClass[]>([]);
  const [subjects, setSubjects] = useState<Subject[]>([]);
  const [meta, setMeta] = useState({ current_page: 1, last_page: 1, total: 0 });

  const [search, setSearch] = useState('');
  const [classId, setClassId] = useState('');
  const [subjectId, setSubjectId] = useState('');
  const [questionType, setQuestionType] = useState('');
  const [status, setStatus] = useState(initialStatus);
  const [sortBy, setSortBy] = useState('created_at');
  const [page, setPage] = useState(1);

  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [bulkOpen, setBulkOpen] = useState(false);
  const [bulkJson, setBulkJson] = useState('');

  useEffect(() => {
    setStatus(initialStatus);
    setPage(1);
  }, [initialStatus]);

  useEffect(() => {
    Promise.all([apiRequest<SchoolClass[]>('/classes'), apiRequest<Subject[]>('/subjects')])
      .then(([cRes, sRes]) => {
        setClasses(cRes.data);
        setSubjects(sRes.data);
      })
      .catch(() => {});
  }, []);

  const loadQuestions = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const qs = buildQuery({
        search,
        class_id: classId,
        subject_id: subjectId,
        question_type: questionType,
        status,
        sort_by: sortBy,
        page,
        per_page: 15,
      });
      const res = await apiRequest<Question[]>(`/questions${qs}`);
      setQuestions(res.data);
      if (res.meta) {
        setMeta(res.meta);
      }
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to load questions');
    } finally {
      setLoading(false);
    }
  }, [search, classId, subjectId, questionType, status, sortBy, page]);

  useEffect(() => {
    loadQuestions();
  }, [loadQuestions]);

  const handleDelete = async (id: number) => {
    if (!confirm('Delete this question?')) return;
    try {
      await apiRequest(`/questions/${id}`, { method: 'DELETE' });
      loadQuestions();
    } catch (e: unknown) {
      alert(e instanceof Error ? e.message : 'Delete failed');
    }
  };

  const handleSubmitForApproval = async (id: number) => {
    try {
      await apiRequest(`/questions/${id}/submit`, { method: 'POST' });
      loadQuestions();
    } catch (e: unknown) {
      alert(e instanceof Error ? e.message : 'Submit failed');
    }
  };

  const handleBulkImport = async () => {
    try {
      const parsed = JSON.parse(bulkJson);
      const list = Array.isArray(parsed) ? parsed : parsed.questions;
      const res = await apiRequest<{ imported_count: number }>('/questions/bulk-import', {
        method: 'POST',
        body: JSON.stringify({ questions: list }),
      });
      alert(`Imported ${res.data.imported_count} question(s).`);
      setBulkOpen(false);
      setBulkJson('');
      loadQuestions();
    } catch (e: unknown) {
      alert(e instanceof Error ? e.message : 'Invalid JSON or import error');
    }
  };

  return (
    <div className="space-y-4">
      {/* Filters Bar */}
      <div className="bg-white border border-slate-200 rounded-2xl p-4 flex flex-wrap items-center gap-3">
        <div className="relative flex-1 min-w-[200px]">
          <Search className="h-4 w-4 text-slate-400 absolute left-3 top-2.5" />
          <input
            type="text"
            value={search}
            onChange={(e) => {
              setSearch(e.target.value);
              setPage(1);
            }}
            placeholder="Search Hindi or English question..."
            className="w-full rounded-xl border border-slate-300 pl-9 pr-3 py-2 text-sm"
          />
        </div>

        <select
          value={classId}
          onChange={(e) => {
            setClassId(e.target.value);
            setPage(1);
          }}
          className="rounded-xl border border-slate-300 px-3 py-2 text-sm"
        >
          <option value="">All Classes</option>
          {classes.map((c) => (
            <option key={c.id} value={c.id}>
              {c.name_en}
            </option>
          ))}
        </select>

        <select
          value={subjectId}
          onChange={(e) => {
            setSubjectId(e.target.value);
            setPage(1);
          }}
          className="rounded-xl border border-slate-300 px-3 py-2 text-sm"
        >
          <option value="">All Subjects</option>
          {subjects.map((s) => (
            <option key={s.id} value={s.id}>
              {s.name_en}
            </option>
          ))}
        </select>

        <select
          value={questionType}
          onChange={(e) => {
            setQuestionType(e.target.value);
            setPage(1);
          }}
          className="rounded-xl border border-slate-300 px-3 py-2 text-sm"
        >
          <option value="">All Types</option>
          <option value="mcq">MCQ</option>
          <option value="true_false">True/False</option>
          <option value="fill_blank">Fill Blank</option>
          <option value="matching">Matching</option>
          <option value="interactive">Interactive</option>
        </select>

        <select
          value={status}
          onChange={(e) => {
            setStatus(e.target.value);
            setPage(1);
          }}
          className="rounded-xl border border-slate-300 px-3 py-2 text-sm"
        >
          <option value="">All Statuses</option>
          <option value="draft">Draft</option>
          <option value="pending">Pending</option>
          <option value="approved">Approved</option>
          <option value="published">Published</option>
          <option value="rejected">Rejected</option>
          <option value="changes_requested">Changes Requested</option>
        </select>

        <select
          value={sortBy}
          onChange={(e) => setSortBy(e.target.value)}
          className="rounded-xl border border-slate-300 px-3 py-2 text-sm"
        >
          <option value="created_at">Newest</option>
          <option value="updated_at">Recently Updated</option>
          <option value="difficulty">Difficulty</option>
        </select>

        <button
          type="button"
          onClick={() => setBulkOpen((b) => !b)}
          className="inline-flex items-center gap-1.5 px-3 py-2 rounded-xl border border-slate-300 text-xs font-semibold hover:bg-slate-50"
        >
          <Upload className="h-4 w-4" /> Bulk Import
        </button>

        <Link
          href={`${basePath}/questions/create`}
          className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-indigo-600 text-white text-xs font-semibold hover:bg-indigo-700"
        >
          <Plus className="h-4 w-4" /> New Question
        </Link>
      </div>

      {bulkOpen && (
        <div className="bg-white border border-indigo-200 rounded-2xl p-4 space-y-3">
          <h4 className="text-sm font-bold text-slate-900">Bulk Import Questions (JSON Array)</h4>
          <textarea
            rows={5}
            value={bulkJson}
            onChange={(e) => setBulkJson(e.target.value)}
            placeholder='[{"class_id":1,"subject_id":1,"question_type":"true_false","correct_boolean":true,"translations":{"en":{"question_text":"..."},"hi":{"question_text":"..."}}}]'
            className="w-full rounded-xl border border-slate-300 p-3 font-mono text-xs"
          />
          <div className="flex justify-end gap-2">
            <button
              type="button"
              onClick={() => setBulkOpen(false)}
              className="px-3 py-1.5 rounded-lg border text-xs font-semibold"
            >
              Cancel
            </button>
            <button
              type="button"
              onClick={handleBulkImport}
              className="px-4 py-1.5 rounded-lg bg-indigo-600 text-white text-xs font-semibold"
            >
              Import JSON
            </button>
          </div>
        </div>
      )}

      {loading ? (
        <LoadingState label="Loading questions..." />
      ) : error ? (
        <ErrorState message={error} onRetry={loadQuestions} />
      ) : questions.length === 0 ? (
        <EmptyState
          title="No questions found"
          description="Try clearing your filters or create a new bilingual question."
        />
      ) : (
        <div className="bg-white border border-slate-200 rounded-2xl overflow-hidden shadow-sm">
          <div className="overflow-x-auto">
            <table className="w-full text-left text-sm">
              <thead className="bg-slate-50 border-b border-slate-200 text-xs uppercase text-slate-500">
                <tr>
                  <th className="px-4 py-3">Question (EN / HI)</th>
                  <th className="px-4 py-3">Class &amp; Subject</th>
                  <th className="px-4 py-3">Type</th>
                  <th className="px-4 py-3">Status</th>
                  <th className="px-4 py-3">Ver</th>
                  <th className="px-4 py-3 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {questions.map((q) => {
                  const en = q.translations?.find((t) => t.language_code === 'en')?.question_text || '—';
                  const hi = q.translations?.find((t) => t.language_code === 'hi')?.question_text || '—';
                  const latestComment = q.reviews?.find((r) => r.comments)?.comments;
                  return (
                    <tr key={q.id} className="hover:bg-slate-50/70">
                      <td className="px-4 py-3 max-w-md">
                        <p className="font-semibold text-slate-900 line-clamp-1">{en}</p>
                        <p className="text-xs text-slate-500 line-clamp-1">{hi}</p>
                        {latestComment && (
                          <p className="text-[11px] text-amber-700 mt-0.5">Note: {latestComment}</p>
                        )}
                      </td>
                      <td className="px-4 py-3 text-xs text-slate-600">
                        <div>{q.school_class?.name_en}</div>
                        <div className="text-slate-400">{q.subject?.name_en}</div>
                      </td>
                      <td className="px-4 py-3 text-xs font-medium capitalize text-slate-700">
                        {q.question_type.replace('_', ' ')}
                      </td>
                      <td className="px-4 py-3">
                        <StatusBadge status={q.status} />
                      </td>
                      <td className="px-4 py-3 text-xs text-slate-500">v{q.current_version}</td>
                      <td className="px-4 py-3 text-right">
                        <div className="inline-flex items-center gap-1.5">
                          <Link
                            href={`${basePath}/questions/view?id=${q.id}`}
                            className="p-1.5 rounded-lg border border-slate-200 hover:bg-slate-100 text-slate-600"
                            title="Preview / Edit"
                          >
                            <Eye className="h-3.5 w-3.5" />
                          </Link>
                          <Link
                            href={`${basePath}/questions/view?id=${q.id}&mode=edit`}
                            className="p-1.5 rounded-lg border border-slate-200 hover:bg-slate-100 text-slate-600"
                            title="Edit"
                          >
                            <Pencil className="h-3.5 w-3.5" />
                          </Link>
                          {['draft', 'rejected', 'changes_requested'].includes(q.status) && (
                            <button
                              type="button"
                              onClick={() => handleSubmitForApproval(q.id)}
                              className="p-1.5 rounded-lg border border-indigo-200 bg-indigo-50 text-indigo-600 hover:bg-indigo-100"
                              title="Submit for Approval"
                            >
                              <Send className="h-3.5 w-3.5" />
                            </button>
                          )}
                          <button
                            type="button"
                            onClick={() => handleDelete(q.id)}
                            className="p-1.5 rounded-lg border border-rose-200 text-rose-600 hover:bg-rose-50"
                            title="Delete"
                          >
                            <Trash2 className="h-3.5 w-3.5" />
                          </button>
                        </div>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>

          <div className="px-4 py-3 border-t border-slate-200 flex items-center justify-between text-xs text-slate-600">
            <span>
              Total: {meta.total} • Page {meta.current_page} of {meta.last_page}
            </span>
            <div className="flex gap-2">
              <button
                type="button"
                disabled={page <= 1}
                onClick={() => setPage((p) => p - 1)}
                className="px-3 py-1 rounded-lg border border-slate-300 disabled:opacity-40"
              >
                Previous
              </button>
              <button
                type="button"
                disabled={page >= meta.last_page}
                onClick={() => setPage((p) => p + 1)}
                className="px-3 py-1 rounded-lg border border-slate-300 disabled:opacity-40"
              >
                Next
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
