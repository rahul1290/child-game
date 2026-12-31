'use client';

import React, { useEffect, useState } from 'react';
import Link from 'next/link';
import { Palette, Plus, Save, Send, Trash2 } from 'lucide-react';
import { apiRequest } from '@/lib/api-client';
import { Difficulty, Question, QuestionType, SchoolClass, Subject, Topic } from '@/types/api';

export function QuestionForm({
  existingQuestion,
  onSaved,
}: {
  existingQuestion?: Question;
  onSaved?: (q: Question) => void;
}) {
  const [classes, setClasses] = useState<SchoolClass[]>([]);
  const [subjects, setSubjects] = useState<Subject[]>([]);
  const [topics, setTopics] = useState<Topic[]>([]);

  const [classId, setClassId] = useState<number>(existingQuestion?.class_id || 1);
  const [subjectId, setSubjectId] = useState<number>(existingQuestion?.subject_id || 1);
  const [topicId, setTopicId] = useState<number | ''>(existingQuestion?.topic_id || '');
  const [questionType, setQuestionType] = useState<QuestionType>(existingQuestion?.question_type || 'mcq');
  const [difficulty, setDifficulty] = useState<Difficulty>(existingQuestion?.difficulty || 'easy');
  const [points, setPoints] = useState<number>(existingQuestion?.points || 10);

  const enTrans = existingQuestion?.translations?.find((t) => t.language_code === 'en');
  const hiTrans = existingQuestion?.translations?.find((t) => t.language_code === 'hi');

  const [qEn, setQEn] = useState(enTrans?.question_text || '');
  const [qHi, setQHi] = useState(hiTrans?.question_text || '');
  const [expEn, setExpEn] = useState(enTrans?.explanation_text || '');
  const [expHi, setExpHi] = useState(hiTrans?.explanation_text || '');
  const [hintEn, setHintEn] = useState(enTrans?.hint_text || '');
  const [hintHi, setHintHi] = useState(hiTrans?.hint_text || '');

  const [options, setOptions] = useState(
    existingQuestion?.options?.length
      ? existingQuestion.options.map((o) => ({
          option_key: o.option_key,
          is_correct: o.is_correct,
          text_en: o.translations?.find((t) => t.language_code === 'en')?.option_text || '',
          text_hi: o.translations?.find((t) => t.language_code === 'hi')?.option_text || '',
        }))
      : [
          { option_key: 'A', is_correct: true, text_en: '', text_hi: '' },
          { option_key: 'B', is_correct: false, text_en: '', text_hi: '' },
          { option_key: 'C', is_correct: false, text_en: '', text_hi: '' },
          { option_key: 'D', is_correct: false, text_en: '', text_hi: '' },
        ]
  );

  const [correctBoolean, setCorrectBoolean] = useState<boolean>(
    Boolean(existingQuestion?.canonical_answer?.correct_value ?? true)
  );

  const [blankAnswers, setBlankAnswers] = useState<string>(
    existingQuestion?.blanks?.[0]?.answers?.map((a) => a.accepted_answer).join(', ') || ''
  );

  const [matches, setMatches] = useState(
    existingQuestion?.matches?.length
      ? existingQuestion.matches.map((m) => ({
          pair_key: m.pair_key,
          left_en: m.translations?.find((t) => t.language_code === 'en')?.left_text || '',
          right_en: m.translations?.find((t) => t.language_code === 'en')?.right_text || '',
          left_hi: m.translations?.find((t) => t.language_code === 'hi')?.left_text || '',
          right_hi: m.translations?.find((t) => t.language_code === 'hi')?.right_text || '',
        }))
      : [
          { pair_key: 'pair_1', left_en: '', right_en: '', left_hi: '', right_hi: '' },
          { pair_key: 'pair_2', left_en: '', right_en: '', left_hi: '', right_hi: '' },
        ]
  );

  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');
  const [message, setMessage] = useState('');

  useEffect(() => {
    Promise.all([apiRequest<SchoolClass[]>('/classes'), apiRequest<Subject[]>('/subjects')])
      .then(([cRes, sRes]) => {
        setClasses(cRes.data);
        setSubjects(sRes.data);
        if (!existingQuestion) {
          if (cRes.data[0]) setClassId(cRes.data[0].id);
          if (sRes.data[0]) setSubjectId(sRes.data[0].id);
        }
      })
      .catch(() => {});
  }, [existingQuestion]);

  useEffect(() => {
    if (!classId || !subjectId) return;
    apiRequest<Topic[]>(`/topics?class_id=${classId}&subject_id=${subjectId}`)
      .then((res) => setTopics(res.data))
      .catch(() => setTopics([]));
  }, [classId, subjectId]);

  const handleSubmit = async (andSubmitForApproval: boolean) => {
    setError('');
    setMessage('');
    setSaving(true);
    try {
      const payload: Record<string, unknown> = {
        class_id: classId,
        subject_id: subjectId,
        topic_id: topicId || null,
        question_type: questionType,
        difficulty,
        points,
        translations: {
          en: { question_text: qEn, explanation_text: expEn, hint_text: hintEn },
          hi: { question_text: qHi, explanation_text: expHi, hint_text: hintHi },
        },
      };

      if (questionType === 'mcq') {
        payload.options = options.map((o, i) => ({
          option_key: o.option_key || String.fromCharCode(65 + i),
          sort_order: i + 1,
          is_correct: o.is_correct,
          translations: { en: o.text_en, hi: o.text_hi },
        }));
      } else if (questionType === 'true_false') {
        payload.correct_boolean = correctBoolean;
      } else if (questionType === 'fill_blank') {
        payload.blanks = [
          {
            blank_key: 'blank_1',
            blank_index: 1,
            accepted_answers: blankAnswers
              .split(',')
              .map((s) => s.trim())
              .filter(Boolean),
          },
        ];
      } else if (questionType === 'matching') {
        payload.matches = matches.map((m, i) => ({
          pair_key: m.pair_key || `pair_${i + 1}`,
          sort_order: i + 1,
          translations: {
            en: { left_text: m.left_en, right_text: m.right_en },
            hi: { left_text: m.left_hi, right_text: m.right_hi },
          },
        }));
      }

      const res = existingQuestion
        ? await apiRequest<Question>(`/questions/${existingQuestion.id}`, {
            method: 'PUT',
            body: JSON.stringify(payload),
          })
        : await apiRequest<Question>('/questions', {
            method: 'POST',
            body: JSON.stringify(payload),
          });

      let saved = res.data;
      if (andSubmitForApproval) {
        const subRes = await apiRequest<Question>(`/questions/${saved.id}/submit`, {
          method: 'POST',
        });
        saved = subRes.data;
        setMessage(`Question #${saved.id} submitted for approval!`);
      } else {
        setMessage(`Question #${saved.id} saved as draft!`);
      }
      if (onSaved) onSaved(saved);
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to save question');
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="bg-white border border-slate-200 rounded-2xl p-6 space-y-6 shadow-sm">
      {!existingQuestion && (
        <div className="rounded-xl bg-indigo-50 border border-indigo-200 px-4 py-3 flex flex-wrap items-center justify-between gap-3">
          <span className="text-xs sm:text-sm text-indigo-900 font-medium">
            Want to build an <strong>Interactive Question</strong> (Counting, Drag &amp; Drop, Sequence, Math Blocks, Milo Quiz)?
          </span>
          <Link
            href="/admin/editor"
            onClick={(e) => {
              if (typeof window !== 'undefined' && window.location.pathname.startsWith('/teacher')) {
                e.preventDefault();
                window.location.href = '/teacher/editor';
              }
            }}
            className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-indigo-600 text-white text-xs font-semibold hover:bg-indigo-700"
          >
            <Palette className="h-3.5 w-3.5" /> Open Visual Editor
          </Link>
        </div>
      )}
      {error && <div className="p-3 rounded-xl bg-rose-50 text-rose-700 text-sm border border-rose-200">{error}</div>}
      {message && (
        <div className="p-3 rounded-xl bg-emerald-50 text-emerald-700 text-sm border border-emerald-200">{message}</div>
      )}

      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4">
        <label className="text-xs font-semibold text-slate-600">
          Class
          <select
            value={classId}
            onChange={(e) => setClassId(Number(e.target.value))}
            className="mt-1 w-full rounded-xl border border-slate-300 px-3 py-2 text-sm text-slate-900"
          >
            {classes.map((c) => (
              <option key={c.id} value={c.id}>
                {c.name_en} ({c.name_hi})
              </option>
            ))}
          </select>
        </label>

        <label className="text-xs font-semibold text-slate-600">
          Subject
          <select
            value={subjectId}
            onChange={(e) => setSubjectId(Number(e.target.value))}
            className="mt-1 w-full rounded-xl border border-slate-300 px-3 py-2 text-sm text-slate-900"
          >
            {subjects.map((s) => (
              <option key={s.id} value={s.id}>
                {s.name_en} ({s.name_hi})
              </option>
            ))}
          </select>
        </label>

        <label className="text-xs font-semibold text-slate-600">
          Topic
          <select
            value={topicId}
            onChange={(e) => setTopicId(e.target.value ? Number(e.target.value) : '')}
            className="mt-1 w-full rounded-xl border border-slate-300 px-3 py-2 text-sm text-slate-900"
          >
            <option value="">All / Optional</option>
            {topics.map((t) => (
              <option key={t.id} value={t.id}>
                {t.name_en}
              </option>
            ))}
          </select>
        </label>

        <label className="text-xs font-semibold text-slate-600">
          Question Type
          <select
            value={questionType}
            onChange={(e) => setQuestionType(e.target.value as QuestionType)}
            className="mt-1 w-full rounded-xl border border-slate-300 px-3 py-2 text-sm text-slate-900"
          >
            <option value="mcq">Multiple Choice (MCQ)</option>
            <option value="true_false">True / False</option>
            <option value="fill_blank">Fill in the Blanks</option>
            <option value="matching">Match the Following</option>
          </select>
        </label>

        <label className="text-xs font-semibold text-slate-600">
          Difficulty
          <select
            value={difficulty}
            onChange={(e) => setDifficulty(e.target.value as Difficulty)}
            className="mt-1 w-full rounded-xl border border-slate-300 px-3 py-2 text-sm text-slate-900"
          >
            <option value="easy">Easy</option>
            <option value="medium">Medium</option>
            <option value="hard">Hard</option>
          </select>
        </label>
      </div>

      {/* Bilingual Question Texts */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        <div className="space-y-3 p-4 rounded-xl bg-slate-50 border border-slate-200">
          <h4 className="text-xs font-bold uppercase text-indigo-600">English Content</h4>
          <textarea
            rows={3}
            value={qEn}
            onChange={(e) => setQEn(e.target.value)}
            placeholder="Question text in English *"
            className="w-full rounded-xl border border-slate-300 px-3 py-2 text-sm bg-white"
          />
          <input
            type="text"
            value={hintEn}
            onChange={(e) => setHintEn(e.target.value)}
            placeholder="Hint (optional)"
            className="w-full rounded-xl border border-slate-300 px-3 py-2 text-sm bg-white"
          />
          <input
            type="text"
            value={expEn}
            onChange={(e) => setExpEn(e.target.value)}
            placeholder="Explanation (optional)"
            className="w-full rounded-xl border border-slate-300 px-3 py-2 text-sm bg-white"
          />
        </div>

        <div className="space-y-3 p-4 rounded-xl bg-orange-50/40 border border-orange-200">
          <h4 className="text-xs font-bold uppercase text-orange-600">Hindi Content (हिन्दी)</h4>
          <textarea
            rows={3}
            value={qHi}
            onChange={(e) => setQHi(e.target.value)}
            placeholder="हिन्दी में प्रश्न लिखें *"
            className="w-full rounded-xl border border-slate-300 px-3 py-2 text-sm bg-white"
          />
          <input
            type="text"
            value={hintHi}
            onChange={(e) => setHintHi(e.target.value)}
            placeholder="संकेत (वैकल्पिक)"
            className="w-full rounded-xl border border-slate-300 px-3 py-2 text-sm bg-white"
          />
          <input
            type="text"
            value={expHi}
            onChange={(e) => setExpHi(e.target.value)}
            placeholder="व्याख्या (वैकल्पिक)"
            className="w-full rounded-xl border border-slate-300 px-3 py-2 text-sm bg-white"
          />
        </div>
      </div>

      {/* Type-Specific Section */}
      {questionType === 'mcq' && (
        <div className="space-y-3">
          <div className="flex items-center justify-between">
            <h4 className="text-sm font-semibold text-slate-900">MCQ Options (Canonical Correct Flag)</h4>
            <button
              type="button"
              onClick={() =>
                setOptions((prev) => [
                  ...prev,
                  { option_key: String.fromCharCode(65 + prev.length), is_correct: false, text_en: '', text_hi: '' },
                ])
              }
              className="inline-flex items-center gap-1 text-xs font-semibold text-indigo-600"
            >
              <Plus className="h-3.5 w-3.5" /> Add Option
            </button>
          </div>
          {options.map((opt, idx) => (
            <div key={idx} className="grid grid-cols-12 gap-2 items-center">
              <div className="col-span-1 text-center font-bold text-sm text-indigo-600">{opt.option_key}</div>
              <input
                type="text"
                value={opt.text_en}
                onChange={(e) =>
                  setOptions((prev) => prev.map((o, i) => (i === idx ? { ...o, text_en: e.target.value } : o)))
                }
                placeholder="English option"
                className="col-span-4 rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
              />
              <input
                type="text"
                value={opt.text_hi}
                onChange={(e) =>
                  setOptions((prev) => prev.map((o, i) => (i === idx ? { ...o, text_hi: e.target.value } : o)))
                }
                placeholder="हिन्दी विकल्प"
                className="col-span-4 rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
              />
              <label className="col-span-2 flex items-center gap-1.5 text-xs font-medium text-slate-700">
                <input
                  type="radio"
                  name="mcq_correct"
                  checked={opt.is_correct}
                  onChange={() =>
                    setOptions((prev) => prev.map((o, i) => ({ ...o, is_correct: i === idx })))
                  }
                />
                Correct
              </label>
              <button
                type="button"
                onClick={() => options.length > 2 && setOptions((prev) => prev.filter((_, i) => i !== idx))}
                className="col-span-1 text-rose-500 hover:text-rose-700"
              >
                <Trash2 className="h-4 w-4" />
              </button>
            </div>
          ))}
        </div>
      )}

      {questionType === 'true_false' && (
        <div className="flex items-center gap-6 p-4 rounded-xl bg-slate-50 border border-slate-200">
          <span className="text-sm font-semibold text-slate-700">Canonical Correct Answer:</span>
          <label className="flex items-center gap-2 text-sm font-medium">
            <input type="radio" checked={correctBoolean === true} onChange={() => setCorrectBoolean(true)} />
            True / सही
          </label>
          <label className="flex items-center gap-2 text-sm font-medium">
            <input type="radio" checked={correctBoolean === false} onChange={() => setCorrectBoolean(false)} />
            False / गलत
          </label>
        </div>
      )}

      {questionType === 'fill_blank' && (
        <div>
          <label className="block text-sm font-semibold text-slate-700">
            Accepted Answers (comma-separated, e.g. &quot;apple, Apple&quot;)
            <input
              type="text"
              value={blankAnswers}
              onChange={(e) => setBlankAnswers(e.target.value)}
              className="mt-1 w-full rounded-xl border border-slate-300 px-3 py-2 text-sm"
            />
          </label>
        </div>
      )}

      {questionType === 'matching' && (
        <div className="space-y-3">
          <div className="flex items-center justify-between">
            <h4 className="text-sm font-semibold text-slate-900">Matching Pairs (EN & HI)</h4>
            <button
              type="button"
              onClick={() =>
                setMatches((prev) => [
                  ...prev,
                  { pair_key: `pair_${prev.length + 1}`, left_en: '', right_en: '', left_hi: '', right_hi: '' },
                ])
              }
              className="inline-flex items-center gap-1 text-xs font-semibold text-indigo-600"
            >
              <Plus className="h-3.5 w-3.5" /> Add Pair
            </button>
          </div>
          {matches.map((m, idx) => (
            <div key={idx} className="grid grid-cols-1 md:grid-cols-4 gap-2">
              <input
                type="text"
                value={m.left_en}
                onChange={(e) => setMatches((p) => p.map((x, i) => (i === idx ? { ...x, left_en: e.target.value } : x)))}
                placeholder="Left (EN)"
                className="rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
              />
              <input
                type="text"
                value={m.right_en}
                onChange={(e) => setMatches((p) => p.map((x, i) => (i === idx ? { ...x, right_en: e.target.value } : x)))}
                placeholder="Right (EN)"
                className="rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
              />
              <input
                type="text"
                value={m.left_hi}
                onChange={(e) => setMatches((p) => p.map((x, i) => (i === idx ? { ...x, left_hi: e.target.value } : x)))}
                placeholder="बायाँ (HI)"
                className="rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
              />
              <input
                type="text"
                value={m.right_hi}
                onChange={(e) => setMatches((p) => p.map((x, i) => (i === idx ? { ...x, right_hi: e.target.value } : x)))}
                placeholder="दायाँ (HI)"
                className="rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
              />
            </div>
          ))}
        </div>
      )}

      <div className="flex flex-wrap items-center justify-between gap-3 pt-4 border-t border-slate-200">
        <label className="text-xs font-semibold text-slate-600 flex items-center gap-2">
          Points
          <input
            type="number"
            value={points}
            onChange={(e) => setPoints(Number(e.target.value))}
            className="w-20 rounded-lg border border-slate-300 px-2.5 py-1.5 text-sm"
          />
        </label>

        <div className="flex gap-3">
          <button
            type="button"
            disabled={saving}
            onClick={() => handleSubmit(false)}
            className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-slate-800 hover:bg-slate-900 text-white text-sm font-semibold disabled:opacity-50"
          >
            <Save className="h-4 w-4" /> Save Draft
          </button>
          <button
            type="button"
            disabled={saving}
            onClick={() => handleSubmit(true)}
            className="inline-flex items-center gap-2 px-5 py-2 rounded-xl bg-indigo-600 hover:bg-indigo-700 text-white text-sm font-semibold disabled:opacity-50"
          >
            <Send className="h-4 w-4" /> Submit for Approval
          </button>
        </div>
      </div>
    </div>
  );
}
