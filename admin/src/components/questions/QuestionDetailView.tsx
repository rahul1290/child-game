'use client';

import React, { useCallback, useEffect, useState } from 'react';
import { useSearchParams } from 'next/navigation';
import { apiRequest } from '@/lib/api-client';
import { Question } from '@/types/api';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { ErrorState, LoadingState } from '@/components/ui/StateViews';
import { StatusBadge } from '@/components/ui/StatusBadge';
import { QuestionForm } from '@/components/questions/QuestionForm';
import { VisualQuestionEditor } from '@/components/editor/VisualQuestionEditor';
import { InteractivePreviewPlayer } from '@/components/editor/InteractivePreviewPlayer';

export function QuestionDetailView({ role }: { role: 'admin' | 'teacher' }) {
  const searchParams = useSearchParams();
  const questionId = searchParams.get('id');
  const [question, setQuestion] = useState<Question | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [lang, setLang] = useState<'en' | 'hi'>('en');
  const [tab, setTab] = useState<'preview' | 'edit'>(
    searchParams.get('mode') === 'edit' ? 'edit' : 'preview'
  );

  const load = useCallback(async () => {
    if (!questionId) {
      setError('No question ID provided.');
      setLoading(false);
      return;
    }
    setLoading(true);
    try {
      const res = await apiRequest<Question>(`/questions/${questionId}`);
      setQuestion(res.data);
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to load question');
    } finally {
      setLoading(false);
    }
  }, [questionId]);

  useEffect(() => {
    load();
  }, [load]);

  return (
    <DashboardShell
      role={role}
      title={questionId ? `Question #${questionId}` : 'Question Detail'}
      subtitle={
        role === 'admin'
          ? 'Preview, edit, and inspect version history'
          : 'Preview, edit draft, or view admin feedback'
      }
      actions={
        <div className="flex gap-2">
          <button
            type="button"
            onClick={() => setTab('preview')}
            className={`px-3 py-1.5 rounded-xl text-xs font-semibold ${
              tab === 'preview' ? 'bg-indigo-600 text-white' : 'border border-slate-300'
            }`}
          >
            Preview
          </button>
          <button
            type="button"
            onClick={() => setTab('edit')}
            className={`px-3 py-1.5 rounded-xl text-xs font-semibold ${
              tab === 'edit' ? 'bg-indigo-600 text-white' : 'border border-slate-300'
            }`}
          >
            Edit
          </button>
        </div>
      }
    >
      {loading ? (
        <LoadingState />
      ) : error || !question ? (
        <ErrorState message={error || 'Question not found'} onRetry={load} />
      ) : tab === 'edit' ? (
        question.question_type === 'interactive' || question.is_interactive ? (
          <VisualQuestionEditor
            initialQuestionId={question.id}
            onSaved={(updated) => {
              setQuestion(updated);
              setTab('preview');
            }}
          />
        ) : (
          <QuestionForm
            existingQuestion={question}
            onSaved={(updated) => {
              setQuestion(updated);
              setTab('preview');
            }}
          />
        )
      ) : (
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
          <div className="lg:col-span-5">
            <div className="flex justify-center gap-2 mb-3">
              <button
                onClick={() => setLang('en')}
                className={`px-3 py-1 rounded-lg text-xs font-semibold ${
                  lang === 'en' ? 'bg-indigo-600 text-white' : 'bg-white border'
                }`}
              >
                English
              </button>
              <button
                onClick={() => setLang('hi')}
                className={`px-3 py-1 rounded-lg text-xs font-semibold ${
                  lang === 'hi' ? 'bg-indigo-600 text-white' : 'bg-white border'
                }`}
              >
                हिन्दी
              </button>
            </div>
            <InteractivePreviewPlayer
              language={lang}
              questionText={question.translations?.find((t) => t.language_code === lang)?.question_text || ''}
              hintText={question.translations?.find((t) => t.language_code === lang)?.hint_text || undefined}
              questionType={question.question_type}
              options={question.options}
              interactionType={question.primary_interaction?.interaction_type?.slug}
              configJson={question.primary_interaction?.config_json}
            />
          </div>

          <div className="lg:col-span-7 space-y-4">
            <div className="bg-white border border-slate-200 rounded-2xl p-5 space-y-2">
              <div className="flex items-center justify-between">
                <StatusBadge status={question.status} />
                <span className="text-xs text-slate-500">Version v{question.current_version}</span>
              </div>
              <p className="text-sm text-slate-700">
                <strong>Class:</strong> {question.school_class?.name_en} • <strong>Subject:</strong>{' '}
                {question.subject?.name_en}
              </p>
              <p className="text-sm text-slate-700">
                <strong>Type:</strong> {question.question_type} • <strong>Difficulty:</strong> {question.difficulty}
              </p>
            </div>

            <div className="bg-white border border-slate-200 rounded-2xl p-5">
              <h3 className="text-sm font-bold text-slate-900 mb-3">Review &amp; Approval History</h3>
              {!question.reviews?.length ? (
                <p className="text-xs text-slate-500">No review events yet.</p>
              ) : (
                <div className="space-y-2">
                  {question.reviews.map((r) => (
                    <div key={r.id} className="rounded-xl bg-slate-50 p-3 text-xs">
                      <div className="flex justify-between font-semibold text-slate-800">
                        <span className="uppercase">{r.action}</span>
                        <span>{new Date(r.created_at).toLocaleString()}</span>
                      </div>
                      {r.comments && <p className="text-slate-600 mt-1">{r.comments}</p>}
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
