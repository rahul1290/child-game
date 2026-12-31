'use client';

import React, { useState } from 'react';
import { CheckCircle2, RotateCcw, Sparkles, XCircle } from 'lucide-react';
import { getVisualForAsset } from './component-registry';
import { InteractionSlug } from '@/types/api';

interface PreviewProps {
  language: 'en' | 'hi';
  questionText: string;
  hintText?: string;
  questionType: string;
  options?: Array<{ option_key: string; is_correct?: boolean; translations?: Array<{ language_code: string; option_text: string }> }>;
  interactionType?: InteractionSlug;
  configJson?: Record<string, unknown> | null;
}

export function InteractivePreviewPlayer({
  language,
  questionText,
  hintText,
  questionType,
  options = [],
  interactionType,
  configJson,
}: PreviewProps) {
  const [feedback, setFeedback] = useState<{ correct: boolean; message: string } | null>(null);
  const [countedIds, setCountedIds] = useState<string[]>([]);
  const [countInput, setCountInput] = useState<string>('');
  const [mappings, setMappings] = useState<Record<string, string>>({});
  const [selectedDraggable, setSelectedDraggable] = useState<string | null>(null);
  const [sequenceOrder, setSequenceOrder] = useState<string[]>([]);
  const [selectedHotspots, setSelectedHotspots] = useState<string[]>([]);
  const [selectedChoice, setSelectedChoice] = useState<string | null>(null);
  const [leftPick, setLeftPick] = useState<string | null>(null);
  const [matchPairs, setMatchPairs] = useState<Record<string, string>>({});

  const reset = () => {
    setFeedback(null);
    setCountedIds([]);
    setCountInput('');
    setMappings({});
    setSelectedDraggable(null);
    setSequenceOrder([]);
    setSelectedHotspots([]);
    setSelectedChoice(null);
    setLeftPick(null);
    setMatchPairs({});
  };

  const showResult = (isCorrect: boolean) => {
    setFeedback({
      correct: isCorrect,
      message: isCorrect
        ? language === 'hi'
          ? 'माइलो: शाबाश! बिल्कुल सही उत्तर!'
          : 'Milo: Hooray! Brilliant job!'
        : language === 'hi'
        ? 'माइलो: अच्छा प्रयास! फिर से कोशिश करें।'
        : 'Milo: Nice try! Let us try again!',
    });
  };

  const cfg = (configJson || {}) as Record<string, any>;
  const answer = (cfg.answer || {}) as Record<string, any>;
  const bg = cfg.canvas?.background || '#EEF2FF';

  return (
    <div className="mx-auto w-full max-w-[360px] rounded-[28px] border-4 border-slate-800 bg-white shadow-xl overflow-hidden">
      {/* Phone Top Bar */}
      <div className="bg-slate-800 text-white px-4 py-2 flex items-center justify-between text-xs">
        <span className="font-semibold">Mobile Preview ({language.toUpperCase()})</span>
        <button onClick={reset} className="inline-flex items-center gap-1 text-slate-300 hover:text-white">
          <RotateCcw className="h-3.5 w-3.5" /> Reset
        </button>
      </div>

      <div className="p-4 min-h-[460px] flex flex-col justify-between" style={{ backgroundColor: bg }}>
        <div>
          {/* Milo Banner */}
          <div className="flex items-center gap-2.5 bg-white/90 rounded-2xl p-2.5 shadow-sm border border-indigo-100 mb-3">
            <div className="h-10 w-10 rounded-full bg-indigo-100 flex items-center justify-center text-xl">🦉</div>
            <div className="text-xs leading-snug text-slate-700">
              <p className="font-bold text-indigo-700">{language === 'hi' ? 'माइलो' : 'Milo'}</p>
              <p>{hintText || (language === 'hi' ? 'ध्यान से देखकर हल करें!' : 'Look carefully and solve!')}</p>
            </div>
          </div>

          <h3 className="text-base font-bold text-slate-900 bg-white/85 rounded-xl p-3 shadow-sm mb-3">
            {questionText || (language === 'hi' ? 'प्रश्न पाठ यहाँ दिखेगा' : 'Question prompt appears here')}
          </h3>

          {/* Standard MCQ preview */}
          {questionType === 'mcq' && (
            <div className="space-y-2">
              {options.map((opt) => {
                const text =
                  opt.translations?.find((t) => t.language_code === language)?.option_text || opt.option_key;
                return (
                  <button
                    key={opt.option_key}
                    onClick={() => showResult(Boolean(opt.is_correct))}
                    className="w-full text-left px-3.5 py-2.5 rounded-xl bg-white border-2 border-indigo-100 hover:border-indigo-400 text-sm font-medium text-slate-800 shadow-sm"
                  >
                    <span className="font-bold text-indigo-600 mr-2">{opt.option_key}.</span>
                    {text}
                  </button>
                );
              })}
            </div>
          )}

          {/* Interactive Renderers Simulation */}
          {questionType === 'interactive' && interactionType === 'object_counting' && (
            <div>
              <div className="flex flex-wrap gap-2 justify-center bg-white/70 rounded-xl p-3 min-h-[140px]">
                {(cfg.objects || []).map((obj: any) => {
                  const vis = getVisualForAsset(obj.asset_key);
                  const tapped = countedIds.includes(obj.id);
                  return (
                    <button
                      key={obj.id}
                      onClick={() => {
                        const next = tapped
                          ? countedIds.filter((id) => id !== obj.id)
                          : [...countedIds, obj.id];
                        setCountedIds(next);
                        setCountInput(String(next.length));
                      }}
                      className={`h-14 w-14 rounded-xl border-2 flex flex-col items-center justify-center transition ${
                        tapped ? 'border-emerald-500 bg-emerald-50 scale-105' : `${vis.border} ${vis.bg}`
                      }`}
                    >
                      <span className="text-2xl">{vis.emoji}</span>
                      {tapped && (
                        <span className="text-[10px] font-bold text-emerald-700">
                          {countedIds.indexOf(obj.id) + 1}
                        </span>
                      )}
                    </button>
                  );
                })}
              </div>
              <div className="mt-3 flex gap-2">
                <input
                  type="number"
                  value={countInput}
                  onChange={(e) => setCountInput(e.target.value)}
                  placeholder={language === 'hi' ? 'कुल संख्या लिखें' : 'Enter count'}
                  className="flex-1 rounded-xl border border-slate-300 bg-white px-3 py-2 text-sm font-bold"
                />
                <button
                  onClick={() => showResult(Number(countInput) === Number(answer.correct_value))}
                  className="px-4 py-2 rounded-xl bg-indigo-600 text-white text-sm font-bold"
                >
                  Check
                </button>
              </div>
            </div>
          )}

          {questionType === 'interactive' && interactionType === 'drag_drop' && (
            <div className="space-y-3">
              <div className="flex flex-wrap gap-2">
                {(cfg.draggables || []).map((d: any) => {
                  const vis = getVisualForAsset(d.asset_key);
                  const active = selectedDraggable === d.id;
                  return (
                    <button
                      key={d.id}
                      onClick={() => setSelectedDraggable(d.id)}
                      className={`px-3 py-2 rounded-xl border-2 text-xs font-semibold flex items-center gap-1.5 bg-white ${
                        active ? 'border-indigo-600 ring-2 ring-indigo-200' : 'border-slate-200'
                      }`}
                    >
                      <span>{vis.emoji}</span>
                      <span>{language === 'hi' ? d.label_hi : d.label_en}</span>
                    </button>
                  );
                })}
              </div>
              <div className="grid grid-cols-2 gap-2">
                {(cfg.drop_zones || []).map((z: any) => (
                  <button
                    key={z.id}
                    onClick={() => {
                      if (selectedDraggable) {
                        setMappings((prev) => ({ ...prev, [selectedDraggable]: z.id }));
                        setSelectedDraggable(null);
                      }
                    }}
                    className="p-3 rounded-xl border-2 border-dashed border-indigo-400 bg-white/80 text-center min-h-[80px]"
                  >
                    <p className="text-xs font-bold text-indigo-700">
                      {language === 'hi' ? z.label_hi : z.label_en}
                    </p>
                    <p className="text-[11px] text-slate-500 mt-1">
                      {Object.entries(mappings)
                        .filter(([, zid]) => zid === z.id)
                        .map(([did]) => did)
                        .join(', ') || 'Tap item then zone'}
                    </p>
                  </button>
                ))}
              </div>
              <button
                onClick={() => {
                  const expected = answer.mappings || {};
                  const keys = Object.keys(expected);
                  const ok =
                    keys.length > 0 &&
                    keys.length === Object.keys(mappings).length &&
                    keys.every((k) => mappings[k] === expected[k]);
                  showResult(ok);
                }}
                className="w-full py-2 rounded-xl bg-indigo-600 text-white text-sm font-bold"
              >
                Check Answer
              </button>
            </div>
          )}

          {questionType === 'interactive' && interactionType === 'sequence_puzzle' && (
            <div className="space-y-3">
              <div className="flex flex-wrap gap-2">
                {(cfg.items || []).map((item: any) => {
                  const idx = sequenceOrder.indexOf(item.id);
                  return (
                    <button
                      key={item.id}
                      onClick={() =>
                        setSequenceOrder((prev) =>
                          prev.includes(item.id) ? prev.filter((x) => x !== item.id) : [...prev, item.id]
                        )
                      }
                      className={`px-3 py-2 rounded-xl border-2 text-sm font-bold bg-white ${
                        idx >= 0 ? 'border-indigo-600 bg-indigo-50' : 'border-slate-200'
                      }`}
                    >
                      {idx >= 0 ? `#${idx + 1} ` : ''}
                      {language === 'hi' ? item.label_hi : item.label_en}
                    </button>
                  );
                })}
              </div>
              <button
                onClick={() => {
                  const expected = answer.correct_order || [];
                  const ok =
                    expected.length === sequenceOrder.length &&
                    expected.every((id: string, i: number) => sequenceOrder[i] === id);
                  showResult(ok);
                }}
                className="w-full py-2 rounded-xl bg-indigo-600 text-white text-sm font-bold"
              >
                Verify Order
              </button>
            </div>
          )}

          {questionType === 'interactive' && interactionType === 'math_blocks' && (
            <div className="space-y-3 bg-white/80 rounded-xl p-3">
              <div className="text-center text-2xl font-extrabold text-indigo-700">
                {cfg.expression?.left} {cfg.expression?.operator} {cfg.expression?.right} = ?
              </div>
              <div className="flex gap-2">
                <input
                  type="number"
                  value={countInput}
                  onChange={(e) => setCountInput(e.target.value)}
                  className="flex-1 rounded-xl border border-slate-300 px-3 py-2 text-sm font-bold"
                  placeholder="Answer"
                />
                <button
                  onClick={() => showResult(Number(countInput) === Number(answer.correct_value))}
                  className="px-4 py-2 rounded-xl bg-indigo-600 text-white text-sm font-bold"
                >
                  Solve
                </button>
              </div>
            </div>
          )}

          {questionType === 'interactive' && interactionType === 'object_exploration' && (
            <div className="space-y-3">
              <div className="flex flex-wrap gap-2 justify-center bg-white/80 rounded-xl p-3">
                {(cfg.hotspots || []).map((h: any) => {
                  const vis = getVisualForAsset(h.asset_key);
                  const active = selectedHotspots.includes(h.id);
                  return (
                    <button
                      key={h.id}
                      onClick={() =>
                        setSelectedHotspots((prev) =>
                          prev.includes(h.id) ? prev.filter((x) => x !== h.id) : [...prev, h.id]
                        )
                      }
                      className={`p-3 rounded-xl border-2 text-xs font-semibold ${
                        active ? 'border-emerald-500 bg-emerald-50' : 'border-slate-200 bg-white'
                      }`}
                    >
                      <div className="text-2xl">{vis.emoji}</div>
                      <div>{language === 'hi' ? h.label_hi : h.label_en}</div>
                    </button>
                  );
                })}
              </div>
              <button
                onClick={() => {
                  const expected = [...(answer.target_ids || [])].sort();
                  const given = [...selectedHotspots].sort();
                  showResult(expected.length > 0 && JSON.stringify(expected) === JSON.stringify(given));
                }}
                className="w-full py-2 rounded-xl bg-indigo-600 text-white text-sm font-bold"
              >
                Check Selection
              </button>
            </div>
          )}

          {questionType === 'interactive' && interactionType === 'interactive_matching' && (
            <div className="space-y-2">
              <div className="grid grid-cols-2 gap-2">
                <div className="space-y-1.5">
                  {(cfg.left_items || []).map((l: any) => (
                    <button
                      key={l.id}
                      onClick={() => setLeftPick(l.id)}
                      className={`w-full px-2.5 py-2 rounded-lg border text-xs font-semibold bg-white ${
                        leftPick === l.id ? 'border-indigo-600 bg-indigo-50' : 'border-slate-200'
                      }`}
                    >
                      {language === 'hi' ? l.label_hi : l.label_en}
                    </button>
                  ))}
                </div>
                <div className="space-y-1.5">
                  {(cfg.right_items || []).map((r: any) => (
                    <button
                      key={r.id}
                      onClick={() => {
                        if (leftPick) {
                          setMatchPairs((prev) => ({ ...prev, [leftPick]: r.id }));
                          setLeftPick(null);
                        }
                      }}
                      className="w-full px-2.5 py-2 rounded-lg border border-slate-200 bg-white text-xs font-semibold"
                    >
                      {language === 'hi' ? r.label_hi : r.label_en}
                    </button>
                  ))}
                </div>
              </div>
              <button
                onClick={() => {
                  const expected = answer.pairs || {};
                  const keys = Object.keys(expected);
                  const ok =
                    keys.length > 0 &&
                    keys.length === Object.keys(matchPairs).length &&
                    keys.every((k) => matchPairs[k] === expected[k]);
                  showResult(ok);
                }}
                className="w-full py-2 rounded-xl bg-indigo-600 text-white text-sm font-bold"
              >
                Check Matches
              </button>
            </div>
          )}

          {questionType === 'interactive' && interactionType === 'character_quiz' && (
            <div className="space-y-2">
              {(cfg.choices || []).map((ch: any) => {
                const vis = getVisualForAsset(ch.asset_key);
                return (
                  <button
                    key={ch.id}
                    onClick={() => {
                      setSelectedChoice(ch.id);
                      showResult(ch.id === answer.correct_choice_id);
                    }}
                    className={`w-full flex items-center gap-3 p-3 rounded-xl border-2 bg-white text-sm font-bold ${
                      selectedChoice === ch.id ? 'border-indigo-600' : 'border-slate-200'
                    }`}
                  >
                    <span className="text-2xl">{vis.emoji}</span>
                    <span>{language === 'hi' ? ch.label_hi : ch.label_en}</span>
                  </button>
                );
              })}
            </div>
          )}
        </div>

        {/* Animated Feedback Footer */}
        {feedback ? (
          <div
            className={`mt-4 rounded-2xl p-3 flex items-center gap-2 text-xs font-semibold border ${
              feedback.correct
                ? 'bg-emerald-50 text-emerald-800 border-emerald-200'
                : 'bg-amber-50 text-amber-800 border-amber-200'
            }`}
          >
            {feedback.correct ? (
              <CheckCircle2 className="h-5 w-5 text-emerald-600 shrink-0" />
            ) : (
              <XCircle className="h-5 w-5 text-amber-600 shrink-0" />
            )}
            <span>{feedback.message}</span>
          </div>
        ) : (
          <div className="mt-4 flex items-center justify-center gap-1.5 text-xs text-slate-500">
            <Sparkles className="h-3.5 w-3.5 text-indigo-500" />
            <span>Schema v1 Interactive Renderer Preview</span>
          </div>
        )}
      </div>
    </div>
  );
}
