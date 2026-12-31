'use client';

import React, { useEffect, useRef, useState } from 'react';
import {
  AlertCircle,
  CheckCircle2,
  Eye,
  Plus,
  Rocket,
  Save,
  Send,
  Shapes,
  Sparkles,
  Trash2,
  Upload,
} from 'lucide-react';
import { apiRequest } from '@/lib/api-client';
import {
  ActivityAssetItem,
  ActivityTemplateItem,
  ActivityTypeItem,
  LearningWorld,
  ToddlerActivity,
} from '@/types/api';
import { LoadingState } from '@/components/ui/StateViews';

interface CanvasObject {
  id: string;
  emoji: string;
  label_en: string;
  label_hi: string;
  color_hex: string;
  color_key?: string;
  x: number;
  y: number;
}

const PALETTE_OBJECTS: Array<{ emoji: string; label_en: string; label_hi: string; color_hex: string; color_key: string }> = [
  { emoji: '🍎', label_en: 'Red Apple', label_hi: 'लाल सेब', color_hex: '#EF4444', color_key: 'red' },
  { emoji: '🍌', label_en: 'Yellow Banana', label_hi: 'पीला केला', color_hex: '#FACC15', color_key: 'yellow' },
  { emoji: '🐳', label_en: 'Blue Whale', label_hi: 'नीली व्हेल', color_hex: '#3B82F6', color_key: 'blue' },
  { emoji: '🍃', label_en: 'Green Leaf', label_hi: 'हरी पत्ती', color_hex: '#22C55E', color_key: 'green' },
  { emoji: '⭐', label_en: 'Yellow Star', label_hi: 'पीला तारा', color_hex: '#FACC15', color_key: 'yellow' },
  { emoji: '❤️', label_en: 'Pink Heart', label_hi: 'गुलाबी दिल', color_hex: '#EC4899', color_key: 'pink' },
  { emoji: '🐄', label_en: 'Cow', label_hi: 'गाय', color_hex: '#F97316', color_key: 'orange' },
  { emoji: '🦁', label_en: 'Lion', label_hi: 'शेर', color_hex: '#F59E0B', color_key: 'yellow' },
  { emoji: '🐘', label_en: 'Elephant', label_hi: 'हाथी', color_hex: '#64748B', color_key: 'blue' },
  { emoji: '🦆', label_en: 'Duck', label_hi: 'बत्तख', color_hex: '#FACC15', color_key: 'yellow' },
  { emoji: '🦋', label_en: 'Butterfly', label_hi: 'तितली', color_hex: '#EC4899', color_key: 'pink' },
  { emoji: '🍇', label_en: 'Grapes', label_hi: 'अंगूर', color_hex: '#8B5CF6', color_key: 'purple' },
];

const COLOR_SWATCHES = ['#EF4444', '#3B82F6', '#FACC15', '#22C55E', '#FB923C', '#EC4899', '#8B5CF6'];
const ALL_SHAPES = ['circle', 'square', 'triangle', 'star', 'heart', 'oval', 'rectangle'];

function colorKeyFromHex(hex: string): string {
  const norm = hex.toUpperCase();
  const map: Record<string, string> = {
    '#EF4444': 'red',
    '#3B82F6': 'blue',
    '#FACC15': 'yellow',
    '#22C55E': 'green',
    '#FB923C': 'orange',
    '#EC4899': 'pink',
    '#8B5CF6': 'purple',
  };
  return map[norm] || 'blue';
}

export function VisualActivityEditor({
  role,
  activityId,
}: {
  role: 'admin' | 'teacher';
  activityId?: number | null;
}) {
  const canvasRef = useRef<HTMLDivElement | null>(null);
  const [draggingId, setDraggingId] = useState<string | null>(null);

  const [initialLoading, setInitialLoading] = useState(true);
  const [worlds, setWorlds] = useState<LearningWorld[]>([]);
  const [types, setTypes] = useState<ActivityTypeItem[]>([]);
  const [templates, setTemplates] = useState<ActivityTemplateItem[]>([]);
  const [svgAssets, setSvgAssets] = useState<ActivityAssetItem[]>([]);

  const [learningWorldId, setLearningWorldId] = useState<number>(1);
  const [activityTypeId, setActivityTypeId] = useState<number>(1);
  const [ageGroup, setAgeGroup] = useState<'2-3' | '3-4' | '4-5'>('2-3');
  const [difficulty, setDifficulty] = useState<'easy' | 'medium' | 'hard'>('easy');
  const [starsReward, setStarsReward] = useState<number>(2);
  const [stickerKey, setStickerKey] = useState<string>('sticker_toddler_star');
  const [currentStatus, setCurrentStatus] = useState<string>('draft');

  const [titleEn, setTitleEn] = useState('Color & Play with Milo');
  const [instructionEn, setInstructionEn] = useState('Tap or drag colorful objects with Milo!');
  const [hintEn, setHintEn] = useState('Take your time and look closely!');
  const [feedbackEn, setFeedbackEn] = useState('Wonderful! You did it!');

  const [titleHi, setTitleHi] = useState('माइलो के साथ रंग और खेल');
  const [instructionHi, setInstructionHi] = useState('माइलो के साथ रंगीन चीज़ों पर टैप करें या खींचें!');
  const [hintHi, setHintHi] = useState('ध्यान से देखें!');
  const [feedbackHi, setFeedbackHi] = useState('बहुत बढ़िया! आपने कर दिखाया!');

  const [canvasObjects, setCanvasObjects] = useState<CanvasObject[]>([
    { id: 'obj_1', emoji: '🍎', label_en: 'Red Apple', label_hi: 'लाल सेब', color_hex: '#EF4444', color_key: 'red', x: 28, y: 38 },
    { id: 'obj_2', emoji: '🐳', label_en: 'Blue Whale', label_hi: 'नीली व्हेल', color_hex: '#3B82F6', color_key: 'blue', x: 68, y: 38 },
  ]);
  const [selectedId, setSelectedId] = useState<string>('obj_1');
  const [expectedChoiceId, setExpectedChoiceId] = useState<string>('obj_1');

  // Specialized editor controls matching all 20 toddler renderers
  const [coloringTemplate, setColoringTemplate] = useState<string>('butterfly');
  const [minRegions, setMinRegions] = useState<number>(4);
  const [targetCount, setTargetCount] = useState<number>(4);
  const [selectedShapes, setSelectedShapes] = useState<string[]>(['circle', 'square', 'triangle', 'star']);
  const [animalSoundKey, setAnimalSoundKey] = useState<string>('cow');
  const [animalSoundEn, setAnimalSoundEn] = useState<string>('Moooo! Moooo!');
  const [animalSoundHi, setAnimalSoundHi] = useState<string>('माँ! माँ!');
  const [tracingShape, setTracingShape] = useState<'circle' | 'triangle'>('circle');

  const [miloIntroState, setMiloIntroState] = useState<string>('waving');
  const [miloSuccessState, setMiloSuccessState] = useState<string>('celebrating');

  const [audioPathEn, setAudioPathEn] = useState<string>('');
  const [svgNameEn, setSvgNameEn] = useState('');
  const [svgCode, setSvgCode] = useState('');

  const [previewOpen, setPreviewOpen] = useState(false);
  const [previewLang, setPreviewLang] = useState<'en' | 'hi'>('en');
  const [savedActivityId, setSavedActivityId] = useState<number | null>(activityId || null);
  const [statusMessage, setStatusMessage] = useState<{ kind: 'success' | 'error'; text: string } | null>(null);
  const [busy, setBusy] = useState(false);

  const hydrateFromConfig = (
    typeSlug: string,
    cfg: Record<string, unknown>,
    ans: Record<string, unknown>
  ) => {
    if (cfg.template_key) setColoringTemplate(String(cfg.template_key));
    if (typeof cfg.min_regions_to_complete === 'number') setMinRegions(cfg.min_regions_to_complete);
    if (typeof cfg.target_count === 'number') setTargetCount(cfg.target_count);
    if (Array.isArray(cfg.shapes)) {
      setSelectedShapes(cfg.shapes.map((s) => String(s)));
    }
    if (cfg.sound_key) setAnimalSoundKey(String(cfg.sound_key));
    if (cfg.sound_phrase_en) setAnimalSoundEn(String(cfg.sound_phrase_en));
    if (cfg.sound_phrase_hi) setAnimalSoundHi(String(cfg.sound_phrase_hi));
    if (cfg.shape === 'triangle' || cfg.shape === 'circle') setTracingShape(cfg.shape);

    // Extract display objects from items, choices, animals, or pairs
    const sourceList =
      (Array.isArray(cfg.items) && cfg.items) ||
      (Array.isArray(cfg.choices) && cfg.choices) ||
      (Array.isArray(cfg.animals) && cfg.animals) ||
      (Array.isArray(cfg.pairs) && cfg.pairs) ||
      (Array.isArray(cfg.options) && cfg.options) ||
      [];

    if (sourceList.length > 0) {
      const mapped: CanvasObject[] = sourceList.map((raw, idx) => {
        const m = raw as Record<string, unknown>;
        const colHex = String(m.color_hex || COLOR_SWATCHES[idx % COLOR_SWATCHES.length]);
        return {
          id: String(m.id || `obj_${idx + 1}`),
          emoji: String(m.emoji || (cfg.object_emoji ? cfg.object_emoji : '⭐')),
          label_en: String(m.label_en || m.name_en || `Item ${idx + 1}`),
          label_hi: String(m.label_hi || m.name_hi || `वस्तु ${idx + 1}`),
          color_hex: colHex,
          color_key: String(m.color_key || colorKeyFromHex(colHex)),
          x: typeof m.x === 'number' ? m.x : 24 + ((idx * 26) % 60),
          y: typeof m.y === 'number' ? m.y : idx < 2 ? 34 : 68,
        };
      });
      setCanvasObjects(mapped);
      const ansCorrectId = ans.correct_id || cfg.target_id;
      if (ansCorrectId && mapped.some((o) => o.id === String(ansCorrectId))) {
        setExpectedChoiceId(String(ansCorrectId));
      } else {
        setExpectedChoiceId(mapped[0].id);
      }
      setSelectedId(mapped[0].id);
    } else if (cfg.object_emoji && (typeSlug === 'object_counting' || typeSlug === 'count_and_drag')) {
      setCanvasObjects([
        {
          id: 'obj_count',
          emoji: String(cfg.object_emoji),
          label_en: 'Counting Object',
          label_hi: 'गिनने की वस्तु',
          color_hex: '#EF4444',
          color_key: 'red',
          x: 50,
          y: 48,
        },
      ]);
      setSelectedId('obj_count');
    }
  };

  useEffect(() => {
    const boot = async () => {
      setInitialLoading(true);
      try {
        const [wRes, tRes, tplRes, aRes] = await Promise.all([
          apiRequest<LearningWorld[]>('/learning-worlds'),
          apiRequest<ActivityTypeItem[]>('/activity-types'),
          apiRequest<ActivityTemplateItem[]>('/activity-templates'),
          apiRequest<ActivityAssetItem[]>('/activity-assets?asset_type=svg'),
        ]);
        setWorlds(wRes.data);
        setTypes(tRes.data);
        setTemplates(tplRes.data);
        setSvgAssets(aRes.data);

        if (wRes.data.length > 0 && !activityId) setLearningWorldId(wRes.data[0].id);
        if (tRes.data.length > 0 && !activityId) setActivityTypeId(tRes.data[0].id);
        if (!activityId) {
          setSavedActivityId(null);
          setCurrentStatus('draft');
        }

        if (activityId) {
          setSavedActivityId(activityId);
          const actRes = await apiRequest<ToddlerActivity>(`/activities/${activityId}`);
          const act = actRes.data;
          setLearningWorldId(act.learning_world_id);
          setActivityTypeId(act.activity_type_id);
          setAgeGroup(act.age_group);
          setDifficulty(act.difficulty);
          setStarsReward(act.stars_reward);
          setStickerKey(act.sticker_key || 'sticker_toddler_star');
          setCurrentStatus(act.status || 'draft');

          const en = act.translations?.find((t) => t.language_code === 'en');
          const hi = act.translations?.find((t) => t.language_code === 'hi');
          if (en) {
            setTitleEn(en.title);
            setInstructionEn(en.instruction_text);
            setHintEn(en.hint_text || '');
            setFeedbackEn(en.positive_feedback || '');
            setAudioPathEn(en.audio_path || '');
          }
          if (hi) {
            setTitleHi(hi.title);
            setInstructionHi(hi.instruction_text);
            setHintHi(hi.hint_text || '');
            setFeedbackHi(hi.positive_feedback || '');
          }

          const milo = act.configuration?.milo_settings_json as Record<string, unknown> | undefined;
          if (milo?.intro_state) setMiloIntroState(String(milo.intro_state));
          if (milo?.success_state) setMiloSuccessState(String(milo.success_state));

          const cfg = (act.configuration?.config_json || {}) as Record<string, unknown>;
          const ans = (act.answer?.answer_json || {}) as Record<string, unknown>;
          const slug = act.activity_type?.slug || tRes.data.find((t) => t.id === act.activity_type_id)?.slug || 'color_matching';
          hydrateFromConfig(slug, cfg, ans);
        }
      } catch (e: unknown) {
        setStatusMessage({
          kind: 'error',
          text: e instanceof Error ? e.message : 'Failed to load editor data',
        });
      } finally {
        setInitialLoading(false);
      }
    };
    boot();
  }, [activityId]);

  const currentType = types.find((t) => t.id === activityTypeId);
  const typeSlug = currentType?.slug || 'color_matching';

  const buildConfigAndAnswer = () => {
    const base = { schema_version: 1, activity_type: typeSlug };
    const safeObjects = canvasObjects.length > 0 ? canvasObjects : [
      { id: 'obj_1', emoji: '🍎', label_en: 'Apple', label_hi: 'सेब', color_hex: '#EF4444', color_key: 'red', x: 35, y: 45 },
    ];
    const validCorrectId = safeObjects.some((o) => o.id === expectedChoiceId) ? expectedChoiceId : safeObjects[0].id;

    switch (typeSlug) {
      case 'color_filling':
        return {
          config_json: {
            ...base,
            template_key: coloringTemplate,
            min_regions_to_complete: minRegions,
            palette: ['#EF4444', '#3B82F6', '#FACC15', '#22C55E', '#FB923C', '#EC4899'],
          },
          answer_json: { type: 'coloring', min_regions: minRegions },
        };

      case 'object_counting':
      case 'count_and_drag': {
        const c = Math.max(1, Math.min(10, targetCount));
        return {
          config_json: {
            ...base,
            object_emoji: safeObjects[0].emoji,
            target_count: c,
            total_available: c + 2,
            basket_label_en: 'Picnic Basket',
            basket_label_hi: 'पिकनिक टोकरी',
            choices: [Math.max(1, c - 1), c, c + 2],
          },
          answer_json: { type: typeSlug === 'count_and_drag' ? 'count' : 'number', correct_value: c, target_count: c },
        };
      }

      case 'shape_matching': {
        const shapes = selectedShapes.length >= 2 ? selectedShapes : ['circle', 'square', 'triangle', 'star'];
        return {
          config_json: { ...base, shapes },
          answer_json: { type: 'shapes', correct: shapes },
        };
      }

      case 'animal_sound':
        return {
          config_json: {
            ...base,
            sound_key: animalSoundKey,
            sound_phrase_en: animalSoundEn,
            sound_phrase_hi: animalSoundHi,
            animals: safeObjects.map((o) => ({
              id: o.id,
              emoji: o.emoji,
              name_en: o.label_en,
              name_hi: o.label_hi,
              x: o.x,
              y: o.y,
            })),
          },
          answer_json: { type: 'animal', correct_id: validCorrectId },
        };

      case 'animal_recognition':
      case 'shadow_matching': {
        const pairMap: Record<string, string> = {};
        safeObjects.forEach((o) => {
          pairMap[o.id] = o.id;
        });
        return {
          config_json: {
            ...base,
            target_id: validCorrectId,
            animals: safeObjects.map((o) => ({
              id: o.id,
              emoji: o.emoji,
              name_en: o.label_en,
              name_hi: o.label_hi,
              x: o.x,
              y: o.y,
            })),
          },
          answer_json:
            typeSlug === 'shadow_matching'
              ? { type: 'shadows', pairs: pairMap }
              : { type: 'animal', correct_id: validCorrectId },
        };
      }

      case 'memory_matching':
        return {
          config_json: {
            ...base,
            pairs: safeObjects.slice(0, 4).map((o) => ({
              id: o.id,
              emoji: o.emoji,
              label_en: o.label_en,
              label_hi: o.label_hi,
            })),
          },
          answer_json: { type: 'memory', pairs_count: Math.min(4, safeObjects.length) },
        };

      case 'tracing':
        return {
          config_json: {
            ...base,
            shape: tracingShape,
            stroke_color: safeObjects[0]?.color_hex || '#4F46E5',
          },
          answer_json: { type: 'trace', shape: tracingShape },
        };

      case 'color_matching': {
        const colorPairs: Record<string, string> = {};
        const targets: Array<Record<string, unknown>> = [];
        const seenKeys = new Set<string>();
        const items = safeObjects.map((o) => {
          const ck = o.color_key || colorKeyFromHex(o.color_hex);
          colorPairs[o.id] = ck;
          if (!seenKeys.has(ck)) {
            seenKeys.add(ck);
            targets.push({
              color_key: ck,
              label_en: ck.toUpperCase(),
              label_hi: ck.toUpperCase(),
              color_hex: o.color_hex,
            });
          }
          return { ...o, color_key: ck };
        });
        return {
          config_json: { ...base, items, targets },
          answer_json: { type: 'color_pairs', pairs: colorPairs },
        };
      }

      default:
        return {
          config_json: {
            ...base,
            target_color: safeObjects.find((o) => o.id === validCorrectId)?.color_key || 'blue',
            target_hex: safeObjects.find((o) => o.id === validCorrectId)?.color_hex || '#3B82F6',
            items: safeObjects,
            choices: safeObjects.map((o) => ({
              id: o.id,
              emoji: o.emoji,
              label_en: o.label_en,
              label_hi: o.label_hi,
              color_hex: o.color_hex,
              color_key: o.color_key || colorKeyFromHex(o.color_hex),
              x: o.x,
              y: o.y,
            })),
          },
          answer_json: { type: 'choice', correct_id: validCorrectId },
        };
    }
  };

  const addCanvasObject = (preset: (typeof PALETTE_OBJECTS)[number]) => {
    const nextId = `obj_${Date.now().toString().slice(-4)}`;
    setCanvasObjects((prev) => [
      ...prev,
      {
        id: nextId,
        emoji: preset.emoji,
        label_en: preset.label_en,
        label_hi: preset.label_hi,
        color_hex: preset.color_hex,
        color_key: preset.color_key,
        x: 22 + ((prev.length * 18) % 60),
        y: 25 + ((prev.length * 16) % 52),
      },
    ]);
    setSelectedId(nextId);
  };

  const applyTemplate = (tpl: ActivityTemplateItem) => {
    setActivityTypeId(tpl.activity_type_id);
    setTitleEn(tpl.name_en);
    setTitleHi(tpl.name_hi);
    const tSlug = types.find((t) => t.id === tpl.activity_type_id)?.slug || 'color_matching';
    hydrateFromConfig(tSlug, (tpl.default_config || {}) as Record<string, unknown>, {});
    setStatusMessage({ kind: 'success', text: `Applied template: ${tpl.name_en}` });
  };

  const handleCanvasPointerMove = (e: React.PointerEvent<HTMLDivElement>) => {
    if (!draggingId || !canvasRef.current) return;
    const rect = canvasRef.current.getBoundingClientRect();
    const xPct = Math.round(Math.min(88, Math.max(12, ((e.clientX - rect.left) / rect.width) * 100)));
    const yPct = Math.round(Math.min(85, Math.max(15, ((e.clientY - rect.top) / rect.height) * 100)));
    setCanvasObjects((prev) => prev.map((o) => (o.id === draggingId ? { ...o, x: xPct, y: yPct } : o)));
  };

  const handleUploadAudio = async (file: File) => {
    try {
      const fd = new FormData();
      fd.append('file', file);
      fd.append('media_role', 'character_audio');
      const res = await apiRequest<{ file_path: string }>('/media/upload', { method: 'POST', body: fd });
      setAudioPathEn(res.data.file_path);
      setStatusMessage({ kind: 'success', text: 'Audio uploaded and linked to English instruction.' });
    } catch (err: unknown) {
      setStatusMessage({ kind: 'error', text: err instanceof Error ? err.message : 'Audio upload failed' });
    }
  };

  const handleUploadSvgTemplate = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!svgNameEn.trim() || !svgCode.trim()) return;
    try {
      const slug = `svg_${svgNameEn.toLowerCase().replace(/[^a-z0-9]+/g, '_')}`;
      const res = await apiRequest<ActivityAssetItem>('/activity-assets', {
        method: 'POST',
        body: JSON.stringify({
          asset_key: slug,
          asset_type: 'svg',
          name_en: svgNameEn,
          name_hi: svgNameEn,
          svg_content: svgCode,
        }),
      });
      setSvgAssets((prev) => [res.data, ...prev]);
      setColoringTemplate(slug);
      setSvgNameEn('');
      setSvgCode('');
      setStatusMessage({ kind: 'success', text: `Saved SVG coloring template "${res.data.name_en}".` });
    } catch (err: unknown) {
      setStatusMessage({ kind: 'error', text: err instanceof Error ? err.message : 'Failed to save SVG' });
    }
  };

  const saveActivity = async (mode: 'draft' | 'submit' | 'publish') => {
    setBusy(true);
    setStatusMessage(null);
    try {
      const { config_json, answer_json } = buildConfigAndAnswer();
      const payload = {
        learning_world_id: learningWorldId,
        activity_type_id: activityTypeId,
        age_group: ageGroup,
        difficulty,
        stars_reward: starsReward,
        sticker_key: stickerKey,
        translations: {
          en: {
            title: titleEn.trim() || 'Toddler Activity',
            instruction_text: instructionEn.trim() || 'Let us play!',
            hint_text: hintEn.trim() || null,
            positive_feedback: feedbackEn.trim() || 'Great job!',
            audio_path: audioPathEn || null,
          },
          hi: {
            title: titleHi.trim() || titleEn.trim() || 'बाल खेल',
            instruction_text: instructionHi.trim() || instructionEn.trim() || 'चलो खेलें!',
            hint_text: hintHi.trim() || null,
            positive_feedback: feedbackHi.trim() || 'बहुत बढ़िया!',
            audio_path: null,
          },
        },
        config_json,
        answer_json,
        milo_settings_json: {
          intro_state: miloIntroState,
          success_state: miloSuccessState,
          encourage_state: 'encouraging',
        },
      };

      let id = savedActivityId;
      let latestStatus = currentStatus;
      if (id) {
        const res = await apiRequest<ToddlerActivity>(`/activities/${id}`, { method: 'PUT', body: JSON.stringify(payload) });
        latestStatus = res.data.status || latestStatus;
      } else {
        const res = await apiRequest<ToddlerActivity>('/activities', { method: 'POST', body: JSON.stringify(payload) });
        id = res.data.id;
        latestStatus = res.data.status || 'draft';
        setSavedActivityId(id);
      }

      if (mode === 'submit' && id) {
        if (['draft', 'rejected', 'changes_requested'].includes(latestStatus)) {
          const subRes = await apiRequest<ToddlerActivity>(`/activities/${id}/submit`, { method: 'POST' });
          latestStatus = subRes.data.status;
        }
        setCurrentStatus(latestStatus);
        setStatusMessage({ kind: 'success', text: `Activity #${id} saved and submitted for admin approval!` });
      } else if (mode === 'publish' && role === 'admin' && id) {
        await apiRequest(`/activities/${id}/approve`, { method: 'POST', body: JSON.stringify({ comments: 'Approved in Visual Editor' }) });
        const pubRes = await apiRequest<ToddlerActivity>(`/activities/${id}/publish`, { method: 'POST' });
        setCurrentStatus(pubRes.data.status || 'published');
        setStatusMessage({ kind: 'success', text: `Activity #${id} approved and published live to students!` });
      } else {
        setCurrentStatus(latestStatus);
        setStatusMessage({ kind: 'success', text: `Activity #${id} draft saved!` });
      }
    } catch (err: unknown) {
      setStatusMessage({ kind: 'error', text: err instanceof Error ? err.message : 'Save failed' });
    } finally {
      setBusy(false);
    }
  };

  if (initialLoading) {
    return <LoadingState label="Loading visual activity editor..." />;
  }

  const selectedObj = canvasObjects.find((o) => o.id === selectedId);
  const needsCorrectChoice = ['find_color', 'animal_recognition', 'animal_sound', 'picture_puzzle'].includes(typeSlug);

  return (
    <div className="space-y-5">
      {statusMessage && (
        <div
          className={`rounded-xl px-4 py-3 text-sm font-medium flex items-center justify-between border ${
            statusMessage.kind === 'error'
              ? 'bg-rose-50 border-rose-200 text-rose-800'
              : 'bg-emerald-50 border-emerald-200 text-emerald-800'
          }`}
        >
          <span className="inline-flex items-center gap-2">
            {statusMessage.kind === 'error' ? (
              <AlertCircle className="h-4 w-4 shrink-0" />
            ) : (
              <CheckCircle2 className="h-4 w-4 shrink-0" />
            )}
            {statusMessage.text}
          </span>
          <button onClick={() => setStatusMessage(null)} className="text-xs underline">
            Dismiss
          </button>
        </div>
      )}

      {/* Top Settings & Templates Bar */}
      <div className="bg-white rounded-2xl border border-slate-200 p-4 grid grid-cols-1 md:grid-cols-5 gap-3">
        <div>
          <label className="text-xs font-bold text-slate-600">Learning World</label>
          <select value={learningWorldId} onChange={(e) => setLearningWorldId(Number(e.target.value))} className="mt-1 w-full rounded-xl border border-slate-300 px-3 py-2 text-sm">
            {worlds.map((w) => (
              <option key={w.id} value={w.id}>{w.name_en} ({w.name_hi})</option>
            ))}
          </select>
        </div>
        <div>
          <label className="text-xs font-bold text-slate-600">Activity Type</label>
          <select value={activityTypeId} onChange={(e) => setActivityTypeId(Number(e.target.value))} className="mt-1 w-full rounded-xl border border-slate-300 px-3 py-2 text-sm">
            {types.map((t) => (
              <option key={t.id} value={t.id}>{t.name_en}</option>
            ))}
          </select>
        </div>
        <div>
          <label className="text-xs font-bold text-slate-600">Toddler Age Group</label>
          <select value={ageGroup} onChange={(e) => setAgeGroup(e.target.value as '2-3' | '3-4' | '4-5')} className="mt-1 w-full rounded-xl border border-slate-300 px-3 py-2 text-sm">
            <option value="2-3">2–3 Years (Simple)</option>
            <option value="3-4">3–4 Years (Counting &amp; Shapes)</option>
            <option value="4-5">4–5 Years (Memory &amp; Tracing)</option>
          </select>
        </div>
        <div>
          <label className="text-xs font-bold text-slate-600">Difficulty</label>
          <select value={difficulty} onChange={(e) => setDifficulty(e.target.value as 'easy' | 'medium' | 'hard')} className="mt-1 w-full rounded-xl border border-slate-300 px-3 py-2 text-sm">
            <option value="easy">Easy</option>
            <option value="medium">Medium</option>
            <option value="hard">Hard</option>
          </select>
        </div>
        <div>
          <label className="text-xs font-bold text-slate-600">Quick Template</label>
          <select
            defaultValue=""
            onChange={(e) => {
              const found = templates.find((t) => String(t.id) === e.target.value);
              if (found) applyTemplate(found);
            }}
            className="mt-1 w-full rounded-xl border border-slate-300 px-3 py-2 text-sm"
          >
            <option value="">Choose a template...</option>
            {templates.map((tpl) => (
              <option key={tpl.id} value={tpl.id}>{tpl.name_en}</option>
            ))}
          </select>
        </div>
      </div>

      {/* 3-Panel Visual Builder */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-5">
        {/* LEFT: Asset Library & Palette */}
        <div className="lg:col-span-3 bg-white rounded-2xl border border-slate-200 p-4 space-y-4">
          <div className="flex items-center justify-between">
            <h3 className="text-xs font-bold uppercase text-slate-500 flex items-center gap-1.5">
              <Shapes className="h-4 w-4 text-indigo-600" /> Objects &amp; Shapes
            </h3>
            <span className="text-[11px] font-semibold text-slate-400 flex items-center gap-0.5">
              <Plus className="h-3 w-3" /> Tap to add
            </span>
          </div>
          <div className="grid grid-cols-2 gap-2">
            {PALETTE_OBJECTS.map((p) => (
              <button
                key={p.label_en}
                type="button"
                onClick={() => addCanvasObject(p)}
                className="flex flex-col items-center gap-1 p-2 rounded-xl border border-slate-200 hover:border-indigo-400 hover:bg-indigo-50 text-xs font-semibold"
              >
                <span className="text-2xl">{p.emoji}</span>
                <span className="truncate max-w-full">{p.label_en}</span>
              </button>
            ))}
          </div>

          <div className="border-t pt-3 space-y-2">
            <h4 className="text-xs font-bold uppercase text-slate-500">Instruction Audio</h4>
            <input
              type="file"
              accept=".mp3,.wav,.ogg,audio/*"
              onChange={(e) => {
                const f = e.target.files?.[0];
                if (f) handleUploadAudio(f);
              }}
              className="text-xs w-full"
            />
            {audioPathEn && <p className="text-[11px] text-emerald-700 font-medium truncate">Audio: {audioPathEn}</p>}
          </div>

          {role === 'admin' && (
            <form onSubmit={handleUploadSvgTemplate} className="border-t pt-3 space-y-2">
              <h4 className="text-xs font-bold uppercase text-slate-500">Upload SVG Coloring Drawing</h4>
              <input
                type="text"
                placeholder="Template name (e.g. Duck)"
                value={svgNameEn}
                onChange={(e) => setSvgNameEn(e.target.value)}
                className="w-full rounded-lg border border-slate-300 px-2.5 py-1.5 text-xs"
              />
              <textarea
                rows={3}
                placeholder='<svg viewBox="0 0 200 200">...</svg>'
                value={svgCode}
                onChange={(e) => setSvgCode(e.target.value)}
                className="w-full rounded-lg border border-slate-300 px-2.5 py-1.5 text-xs font-mono"
              />
              <button type="submit" className="w-full inline-flex items-center justify-center gap-1.5 py-1.5 rounded-lg bg-slate-800 text-white text-xs font-semibold">
                <Upload className="h-3.5 w-3.5" /> Save SVG Template
              </button>
            </form>
          )}
        </div>

        {/* CENTER: Visual Interactive Canvas */}
        <div className="lg:col-span-5 bg-white rounded-2xl border border-slate-200 p-4 flex flex-col space-y-3">
          <div className="flex items-center justify-between">
            <h3 className="text-xs font-bold uppercase text-slate-500">
              Canvas ({typeSlug}) {savedActivityId ? `• #${savedActivityId} (${currentStatus})` : '• New'}
            </h3>
            <button
              type="button"
              onClick={() => setPreviewOpen(!previewOpen)}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-sky-50 text-sky-700 text-xs font-bold"
            >
              <Eye className="h-3.5 w-3.5" /> {previewOpen ? 'Canvas Edit' : 'Mobile Preview'}
            </button>
          </div>

          {previewOpen ? (
            <div className="flex-1 min-h-[360px] rounded-3xl bg-[#DCEFFE] p-5 flex flex-col justify-between border-4 border-slate-800">
              <div className="flex justify-between items-center">
                <span className="px-2.5 py-1 rounded-full bg-white text-xs font-bold">{ageGroup} yrs</span>
                <div className="flex gap-1">
                  <button type="button" onClick={() => setPreviewLang('en')} className={`px-2 py-0.5 rounded text-xs font-bold ${previewLang === 'en' ? 'bg-indigo-600 text-white' : 'bg-white'}`}>EN</button>
                  <button type="button" onClick={() => setPreviewLang('hi')} className={`px-2 py-0.5 rounded text-xs font-bold ${previewLang === 'hi' ? 'bg-indigo-600 text-white' : 'bg-white'}`}>HI</button>
                </div>
              </div>
              <div className="text-center space-y-3 my-4">
                <h4 className="text-lg font-extrabold text-slate-900">{previewLang === 'hi' ? titleHi : titleEn}</h4>
                <p className="text-xs text-slate-700 font-semibold">{previewLang === 'hi' ? instructionHi : instructionEn}</p>

                {typeSlug === 'color_filling' ? (
                  <div className="bg-white rounded-2xl p-6 text-center">
                    <div className="text-5xl mb-2">
                      {coloringTemplate === 'iron_hero'
                        ? '🦾'
                        : coloringTemplate === 'super_kid'
                        ? '🦸'
                        : coloringTemplate === 'robot_buddy'
                        ? '🤖'
                        : coloringTemplate === 'dino_buddy'
                        ? '🦖'
                        : coloringTemplate === 'unicorn'
                        ? '🦄'
                        : coloringTemplate === 'castle'
                        ? '🏰'
                        : coloringTemplate === 'flower'
                        ? '🌸'
                        : coloringTemplate === 'fish'
                        ? '🐟'
                        : coloringTemplate === 'rocket'
                        ? '🚀'
                        : '🦋'}
                    </div>
                    <p className="text-xs font-bold text-indigo-700">Interactive Vector Coloring ({coloringTemplate})</p>
                  </div>
                ) : (typeSlug === 'object_counting' || typeSlug === 'count_and_drag') ? (
                  <div className="bg-white rounded-2xl p-4 space-y-3">
                    <div className="flex flex-wrap gap-2 justify-center text-3xl">
                      {Array.from({ length: Math.min(10, targetCount) }).map((_, i) => (
                        <span key={i}>{canvasObjects[0]?.emoji || '🍎'}</span>
                      ))}
                    </div>
                    <div className="flex justify-center gap-2">
                      {[Math.max(1, targetCount - 1), targetCount, targetCount + 2].map((n) => (
                        <span key={n} className="px-3 py-1 rounded-xl bg-indigo-600 text-white text-sm font-bold">{n}</span>
                      ))}
                    </div>
                  </div>
                ) : typeSlug === 'shape_matching' ? (
                  <div className="grid grid-cols-2 gap-3 pt-1">
                    {selectedShapes.slice(0, 4).map((sh) => (
                      <div key={sh} className="bg-white rounded-2xl p-3 font-bold text-xs capitalize border-2 border-indigo-200">{sh}</div>
                    ))}
                  </div>
                ) : (
                  <div className="grid grid-cols-2 gap-3 pt-2">
                    {canvasObjects.slice(0, 4).map((obj) => (
                      <div key={obj.id} className="bg-white rounded-2xl p-4 shadow-sm border-2 relative" style={{ borderColor: obj.color_hex }}>
                        {needsCorrectChoice && expectedChoiceId === obj.id && (
                          <span className="absolute top-1.5 right-1.5 text-[10px] px-1.5 py-0.5 rounded bg-emerald-100 text-emerald-700 font-bold">Correct</span>
                        )}
                        <div className="text-4xl">{obj.emoji}</div>
                        <div className="text-xs font-bold mt-1">{previewLang === 'hi' ? obj.label_hi : obj.label_en}</div>
                      </div>
                    ))}
                  </div>
                )}
              </div>
              <div className="bg-white rounded-2xl px-4 py-2.5 flex items-center gap-2 text-xs font-bold text-slate-800">
                <span className="text-xl">🦉</span>
                <span>Milo: {previewLang === 'hi' ? feedbackHi : feedbackEn}</span>
              </div>
            </div>
          ) : (
            <div
              ref={canvasRef}
              onPointerMove={handleCanvasPointerMove}
              onPointerUp={() => setDraggingId(null)}
              onPointerLeave={() => setDraggingId(null)}
              className="relative flex-1 min-h-[360px] rounded-2xl bg-gradient-to-br from-sky-50 to-amber-50 border-2 border-dashed border-sky-300 overflow-hidden p-4 select-none"
            >
              {typeSlug === 'color_filling' ? (
                <div className="h-full flex flex-col items-center justify-center gap-3 text-center">
                  <div className="text-6xl">
                    {coloringTemplate === 'iron_hero'
                      ? '🦾'
                      : coloringTemplate === 'super_kid'
                      ? '🦸'
                      : coloringTemplate === 'robot_buddy'
                      ? '🤖'
                      : coloringTemplate === 'dino_buddy'
                      ? '🦖'
                      : coloringTemplate === 'unicorn'
                      ? '🦄'
                      : coloringTemplate === 'castle'
                      ? '🏰'
                      : coloringTemplate === 'flower'
                      ? '🌸'
                      : coloringTemplate === 'fish'
                      ? '🐟'
                      : coloringTemplate === 'rocket'
                      ? '🚀'
                      : '🦋'}
                  </div>
                  <p className="text-sm font-bold text-slate-800">
                    Vector Coloring Template: <span className="text-indigo-600">{coloringTemplate}</span>
                  </p>
                  <div className="flex flex-wrap gap-2 justify-center">
                    {[
                      'iron_hero',
                      'super_kid',
                      'robot_buddy',
                      'dino_buddy',
                      'unicorn',
                      'castle',
                      'butterfly',
                      'flower',
                      'fish',
                      'rocket',
                      ...svgAssets.map((a) => a.asset_key),
                    ]
                      .filter((v, i, arr) => arr.indexOf(v) === i)
                      .map((tplKey) => (
                        <button
                          key={tplKey}
                          type="button"
                          onClick={() => setColoringTemplate(tplKey)}
                          className={`px-3 py-1.5 rounded-xl text-xs font-bold ${coloringTemplate === tplKey ? 'bg-indigo-600 text-white' : 'bg-white border border-slate-300'}`}
                        >
                          {tplKey}
                        </button>
                      ))}
                  </div>
                </div>
              ) : typeSlug === 'shape_matching' ? (
                <div className="h-full flex flex-col items-center justify-center gap-3 text-center">
                  <p className="text-xs font-bold text-slate-600">Select Shapes for Shape Matching</p>
                  <div className="flex flex-wrap gap-2 justify-center">
                    {ALL_SHAPES.map((sh) => {
                      const active = selectedShapes.includes(sh);
                      return (
                        <button
                          key={sh}
                          type="button"
                          onClick={() =>
                            setSelectedShapes((prev) =>
                              active && prev.length > 2 ? prev.filter((x) => x !== sh) : active ? prev : [...prev, sh]
                            )
                          }
                          className={`px-3 py-2 rounded-xl text-xs font-bold capitalize border-2 ${
                            active ? 'bg-indigo-600 text-white border-indigo-600' : 'bg-white border-slate-300 text-slate-700'
                          }`}
                        >
                          {sh}
                        </button>
                      );
                    })}
                  </div>
                </div>
              ) : typeSlug === 'tracing' ? (
                <div className="h-full flex flex-col items-center justify-center gap-4 text-center">
                  <div className="text-6xl">{tracingShape === 'triangle' ? '🔺' : '⭕'}</div>
                  <div className="flex gap-2">
                    {(['circle', 'triangle'] as const).map((sh) => (
                      <button
                        key={sh}
                        type="button"
                        onClick={() => setTracingShape(sh)}
                        className={`px-4 py-2 rounded-xl text-xs font-bold capitalize ${tracingShape === sh ? 'bg-indigo-600 text-white' : 'bg-white border'}`}
                      >
                        Trace {sh}
                      </button>
                    ))}
                  </div>
                </div>
              ) : (
                <>
                  <span className="text-[11px] text-slate-400 font-medium">Drag items to position • Click to edit</span>
                  {canvasObjects.map((obj) => (
                    <div
                      key={obj.id}
                      role="button"
                      tabIndex={0}
                      onPointerDown={() => {
                        setSelectedId(obj.id);
                        setDraggingId(obj.id);
                      }}
                      style={{ left: `${obj.x}%`, top: `${obj.y}%`, borderColor: obj.color_hex }}
                      className={`absolute -translate-x-1/2 -translate-y-1/2 cursor-grab active:cursor-grabbing bg-white rounded-2xl px-3 py-2 shadow-sm border-2 transition-shadow ${
                        selectedId === obj.id ? 'ring-4 ring-indigo-300 z-10' : ''
                      }`}
                    >
                      <div className="text-3xl text-center">{obj.emoji}</div>
                      <div className="text-[11px] font-bold text-slate-800 whitespace-nowrap">{obj.label_en}</div>
                    </div>
                  ))}
                </>
              )}
            </div>
          )}

          {/* Action Buttons */}
          <div className="flex flex-wrap gap-2 pt-1">
            <button
              type="button"
              disabled={busy}
              onClick={() => saveActivity('draft')}
              className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-slate-800 text-white text-xs font-bold disabled:opacity-50"
            >
              <Save className="h-3.5 w-3.5" /> Save Draft
            </button>
            <button
              type="button"
              disabled={busy}
              onClick={() => saveActivity('submit')}
              className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-indigo-600 text-white text-xs font-bold disabled:opacity-50"
            >
              <Send className="h-3.5 w-3.5" /> Submit for Approval
            </button>
            {role === 'admin' && (
              <button
                type="button"
                disabled={busy}
                onClick={() => saveActivity('publish')}
                className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-emerald-600 text-white text-xs font-bold disabled:opacity-50"
              >
                <Rocket className="h-3.5 w-3.5" /> Approve &amp; Publish
              </button>
            )}
          </div>
        </div>

        {/* RIGHT: Bilingual Instructions, Object Properties & Milo Settings */}
        <div className="lg:col-span-4 bg-white rounded-2xl border border-slate-200 p-4 space-y-4">
          <div className="space-y-2">
            <h3 className="text-xs font-bold uppercase text-slate-500">English Content</h3>
            <input type="text" value={titleEn} onChange={(e) => setTitleEn(e.target.value)} placeholder="English Title" className="w-full rounded-xl border border-slate-300 px-3 py-1.5 text-xs font-semibold" />
            <textarea rows={2} value={instructionEn} onChange={(e) => setInstructionEn(e.target.value)} placeholder="English Instruction" className="w-full rounded-xl border border-slate-300 px-3 py-1.5 text-xs" />
            <input type="text" value={hintEn} onChange={(e) => setHintEn(e.target.value)} placeholder="English Hint (optional)" className="w-full rounded-xl border border-slate-300 px-3 py-1.5 text-xs" />
            <input type="text" value={feedbackEn} onChange={(e) => setFeedbackEn(e.target.value)} placeholder="Positive Feedback" className="w-full rounded-xl border border-slate-300 px-3 py-1.5 text-xs" />
          </div>

          <div className="space-y-2 border-t pt-3">
            <h3 className="text-xs font-bold uppercase text-orange-600">Hindi Content (हिन्दी)</h3>
            <input type="text" value={titleHi} onChange={(e) => setTitleHi(e.target.value)} placeholder="हिन्दी शीर्षक" className="w-full rounded-xl border border-slate-300 px-3 py-1.5 text-xs font-semibold" />
            <textarea rows={2} value={instructionHi} onChange={(e) => setInstructionHi(e.target.value)} placeholder="हिन्दी निर्देश" className="w-full rounded-xl border border-slate-300 px-3 py-1.5 text-xs" />
            <input type="text" value={hintHi} onChange={(e) => setHintHi(e.target.value)} placeholder="हिन्दी संकेत (वैकल्पिक)" className="w-full rounded-xl border border-slate-300 px-3 py-1.5 text-xs" />
            <input type="text" value={feedbackHi} onChange={(e) => setFeedbackHi(e.target.value)} placeholder="सकारात्मक प्रतिक्रिया" className="w-full rounded-xl border border-slate-300 px-3 py-1.5 text-xs" />
          </div>

          {needsCorrectChoice && canvasObjects.length > 0 && (
            <div className="border-t pt-3 space-y-1.5">
              <label className="text-xs font-bold uppercase text-emerald-700">Correct Target Answer</label>
              <select
                value={expectedChoiceId}
                onChange={(e) => setExpectedChoiceId(e.target.value)}
                className="w-full rounded-xl border border-emerald-300 bg-emerald-50 px-3 py-1.5 text-xs font-bold"
              >
                {canvasObjects.map((o) => (
                  <option key={o.id} value={o.id}>
                    {o.emoji} {o.label_en} ({o.id})
                  </option>
                ))}
              </select>
            </div>
          )}

          {typeSlug === 'animal_sound' && (
            <div className="border-t pt-3 space-y-2">
              <h4 className="text-xs font-bold uppercase text-slate-500">Animal Sound Settings</h4>
              <div className="grid grid-cols-3 gap-2">
                <select value={animalSoundKey} onChange={(e) => setAnimalSoundKey(e.target.value)} className="rounded-xl border border-slate-300 px-2 py-1.5 text-xs">
                  {['cow', 'lion', 'cat', 'dog', 'duck', 'bird'].map((k) => (
                    <option key={k} value={k}>{k}</option>
                  ))}
                </select>
                <input type="text" value={animalSoundEn} onChange={(e) => setAnimalSoundEn(e.target.value)} placeholder="EN phrase" className="rounded-xl border border-slate-300 px-2 py-1.5 text-xs" />
                <input type="text" value={animalSoundHi} onChange={(e) => setAnimalSoundHi(e.target.value)} placeholder="HI phrase" className="rounded-xl border border-slate-300 px-2 py-1.5 text-xs" />
              </div>
            </div>
          )}

          {selectedObj && !['color_filling', 'shape_matching', 'tracing'].includes(typeSlug) && (
            <div className="border-t pt-3 space-y-2">
              <div className="flex items-center justify-between">
                <h3 className="text-xs font-bold uppercase text-slate-500">
                  Selected: {selectedObj.emoji} {selectedObj.label_en}
                </h3>
                {canvasObjects.length > 1 && (
                  <button
                    type="button"
                    onClick={() => {
                      const remaining = canvasObjects.filter((o) => o.id !== selectedObj.id);
                      setCanvasObjects(remaining);
                      setSelectedId(remaining[0]?.id || '');
                    }}
                    className="text-rose-600 text-xs inline-flex items-center gap-1"
                  >
                    <Trash2 className="h-3.5 w-3.5" /> Remove
                  </button>
                )}
              </div>
              <div className="grid grid-cols-2 gap-2">
                <input
                  type="text"
                  value={selectedObj.label_en}
                  onChange={(e) => setCanvasObjects((prev) => prev.map((o) => (o.id === selectedObj.id ? { ...o, label_en: e.target.value } : o)))}
                  placeholder="EN label"
                  className="rounded-xl border border-slate-300 px-2.5 py-1 text-xs"
                />
                <input
                  type="text"
                  value={selectedObj.label_hi}
                  onChange={(e) => setCanvasObjects((prev) => prev.map((o) => (o.id === selectedObj.id ? { ...o, label_hi: e.target.value } : o)))}
                  placeholder="HI label"
                  className="rounded-xl border border-slate-300 px-2.5 py-1 text-xs"
                />
              </div>
              <div className="flex gap-1.5">
                {COLOR_SWATCHES.map((hex) => (
                  <button
                    key={hex}
                    type="button"
                    onClick={() =>
                      setCanvasObjects((prev) =>
                        prev.map((o) => (o.id === selectedObj.id ? { ...o, color_hex: hex, color_key: colorKeyFromHex(hex) } : o))
                      )
                    }
                    style={{ backgroundColor: hex }}
                    className={`w-6 h-6 rounded-full border-2 ${selectedObj.color_hex === hex ? 'border-slate-900 scale-110' : 'border-white'}`}
                  />
                ))}
              </div>
              <div className="grid grid-cols-2 gap-2">
                <label className="text-[11px] text-slate-600">
                  X: {selectedObj.x}%
                  <input type="range" min={12} max={88} value={selectedObj.x} onChange={(e) => setCanvasObjects((prev) => prev.map((o) => (o.id === selectedObj.id ? { ...o, x: Number(e.target.value) } : o)))} className="w-full" />
                </label>
                <label className="text-[11px] text-slate-600">
                  Y: {selectedObj.y}%
                  <input type="range" min={15} max={85} value={selectedObj.y} onChange={(e) => setCanvasObjects((prev) => prev.map((o) => (o.id === selectedObj.id ? { ...o, y: Number(e.target.value) } : o)))} className="w-full" />
                </label>
              </div>
            </div>
          )}

          {(typeSlug === 'object_counting' || typeSlug === 'count_and_drag') && (
            <div className="border-t pt-3">
              <label className="text-xs font-bold text-slate-600">Target Count (1–10)</label>
              <input type="number" min={1} max={10} value={targetCount} onChange={(e) => setTargetCount(Number(e.target.value))} className="mt-1 w-full rounded-xl border border-slate-300 px-3 py-1.5 text-xs" />
            </div>
          )}

          {typeSlug === 'color_filling' && (
            <div className="border-t pt-3">
              <label className="text-xs font-bold text-slate-600">Regions Required to Complete</label>
              <input type="number" min={1} max={8} value={minRegions} onChange={(e) => setMinRegions(Number(e.target.value))} className="mt-1 w-full rounded-xl border border-slate-300 px-3 py-1.5 text-xs" />
            </div>
          )}

          <div className="border-t pt-3 space-y-2">
            <h3 className="text-xs font-bold uppercase text-indigo-600 flex items-center gap-1">
              <Sparkles className="h-3.5 w-3.5" /> Milo Companion &amp; Reward
            </h3>
            <div className="grid grid-cols-2 gap-2">
              <select value={miloIntroState} onChange={(e) => setMiloIntroState(e.target.value)} className="rounded-xl border border-slate-300 px-2.5 py-1.5 text-xs">
                <option value="waving">Intro: Waving</option>
                <option value="talking">Intro: Talking</option>
                <option value="happy">Intro: Happy</option>
              </select>
              <select value={miloSuccessState} onChange={(e) => setMiloSuccessState(e.target.value)} className="rounded-xl border border-slate-300 px-2.5 py-1.5 text-xs">
                <option value="celebrating">Win: Celebrating</option>
                <option value="happy">Win: Happy</option>
              </select>
            </div>
            <div className="grid grid-cols-2 gap-2">
              <input type="number" min={1} max={5} value={starsReward} onChange={(e) => setStarsReward(Number(e.target.value))} placeholder="Stars" className="rounded-xl border border-slate-300 px-2.5 py-1.5 text-xs" />
              <input type="text" value={stickerKey} onChange={(e) => setStickerKey(e.target.value)} placeholder="Sticker key" className="rounded-xl border border-slate-300 px-2.5 py-1.5 text-xs" />
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
