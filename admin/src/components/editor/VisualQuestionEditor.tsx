'use client';

import React, { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import {
  Copy,
  Eye,
  Palette,
  Plus,
  Save,
  Send,
  Smartphone,
  Trash2,
  Wand2,
} from 'lucide-react';
import { apiRequest } from '@/lib/api-client';
import {
  CanvasNode,
  EditorAnswerState,
  compileInteractionConfig,
  getVisualForAsset,
} from './component-registry';
import { InteractivePreviewPlayer } from './InteractivePreviewPlayer';
import {
  Difficulty,
  EditorComponent,
  InteractionSlug,
  InteractionTemplate,
  Question,
  QuestionMedia,
  SchoolClass,
  Subject,
  Topic,
} from '@/types/api';

const FALLBACK_COMPONENTS: Array<Omit<EditorComponent, 'id' | 'prop_schema'>> = [
  { component_key: 'apple_object', category: 'fruit', label_en: 'Red Apple', label_hi: 'लाल सेब', icon_name: 'apple', default_props: { asset_key: 'red_apple', w: 64, h: 64, interactive: true } },
  { component_key: 'mango_object', category: 'fruit', label_en: 'Mango', label_hi: 'आम', icon_name: 'citrus', default_props: { asset_key: 'mango', w: 64, h: 64, interactive: true } },
  { component_key: 'lion_object', category: 'animal', label_en: 'Lion', label_hi: 'शेर', icon_name: 'cat', default_props: { asset_key: 'lion', w: 72, h: 72, interactive: true } },
  { component_key: 'elephant_object', category: 'animal', label_en: 'Elephant', label_hi: 'हाथी', icon_name: 'paw', default_props: { asset_key: 'elephant', w: 72, h: 72, interactive: true } },
  { component_key: 'circle_shape', category: 'shape', label_en: 'Circle', label_hi: 'वृत्त', icon_name: 'circle', default_props: { asset_key: 'shape_circle', w: 68, h: 68 } },
  { component_key: 'triangle_shape', category: 'shape', label_en: 'Triangle', label_hi: 'त्रिभुज', icon_name: 'triangle', default_props: { asset_key: 'shape_triangle', w: 68, h: 68 } },
  { component_key: 'star_shape', category: 'shape', label_en: 'Star', label_hi: 'तारा', icon_name: 'star', default_props: { asset_key: 'shape_star', w: 68, h: 68 } },
  { component_key: 'number_block', category: 'number_block', label_en: 'Number Block', label_hi: 'संख्या ब्लॉक', icon_name: 'hash', default_props: { asset_key: 'number_block', value: 1, w: 60, h: 60 } },
  { component_key: 'text_label', category: 'text', label_en: 'Text Element', label_hi: 'पाठ तत्व', icon_name: 'type', default_props: { asset_key: 'custom_image', w: 130, h: 42 } },
  { component_key: 'answer_zone', category: 'answer_zone', label_en: 'Answer Zone', label_hi: 'उत्तर क्षेत्र', icon_name: 'square', default_props: { asset_key: 'shape_square', w: 140, h: 96 } },
  { component_key: 'draggable_card', category: 'draggable', label_en: 'Draggable Card', label_hi: 'खींचने योग्य कार्ड', icon_name: 'move', default_props: { asset_key: 'red_apple', w: 100, h: 60 } },
  { component_key: 'milo_widget', category: 'character', label_en: 'Milo Character', label_hi: 'माइलो पात्र', icon_name: 'smile', default_props: { asset_key: 'milo', w: 88, h: 88 } },
  { component_key: 'audio_button', category: 'audio', label_en: 'Audio Control', label_hi: 'ऑडियो नियंत्रण', icon_name: 'volume', default_props: { asset_key: 'audio', w: 56, h: 56 } },
];

const INTERACTION_TYPE_OPTIONS: Array<{ slug: InteractionSlug; label: string }> = [
  { slug: 'object_counting', label: 'Object Counting' },
  { slug: 'drag_drop', label: 'Drag and Drop' },
  { slug: 'sequence_puzzle', label: 'Sequence Puzzle' },
  { slug: 'interactive_matching', label: 'Interactive Matching' },
  { slug: 'object_exploration', label: 'Object Exploration' },
  { slug: 'math_blocks', label: 'Math Blocks' },
  { slug: 'character_quiz', label: 'Character Quiz (Milo)' },
];

export function VisualQuestionEditor({
  initialQuestionId,
  onSaved,
}: {
  initialQuestionId?: number;
  onSaved?: (question: Question) => void;
}) {
  const [classes, setClasses] = useState<SchoolClass[]>([]);
  const [subjects, setSubjects] = useState<Subject[]>([]);
  const [topics, setTopics] = useState<Topic[]>([]);
  const [components, setComponents] = useState<Array<Omit<EditorComponent, 'id' | 'prop_schema'>>>(FALLBACK_COMPONENTS);
  const [templates, setTemplates] = useState<InteractionTemplate[]>([]);
  const [mediaLibrary, setMediaLibrary] = useState<QuestionMedia[]>([]);

  const [questionId, setQuestionId] = useState<number | undefined>(initialQuestionId);
  const [draftId, setDraftId] = useState<number | undefined>(undefined);
  const [classId, setClassId] = useState<number>(1);
  const [subjectId, setSubjectId] = useState<number>(1);
  const [topicId, setTopicId] = useState<number | ''>('');
  const [difficulty, setDifficulty] = useState<Difficulty>('easy');
  const [points, setPoints] = useState<number>(20);

  const [questionTextEn, setQuestionTextEn] = useState('Count the apples on the board!');
  const [questionTextHi, setQuestionTextHi] = useState('बोर्ड पर सेब गिनें!');
  const [hintEn, setHintEn] = useState('Tap each apple as you count.');
  const [hintHi, setHintHi] = useState('गिनते समय प्रत्येक सेब पर टैप करें।');
  const [explanationEn, setExplanationEn] = useState('Counting one by one gives the total.');
  const [explanationHi, setExplanationHi] = useState('एक-एक करके गिनने से कुल संख्या मिलती है।');

  const [interactionType, setInteractionType] = useState<InteractionSlug>('object_counting');
  const [canvasBg, setCanvasBg] = useState('#FEF3C7');
  const [nodes, setNodes] = useState<CanvasNode[]>([
    {
      id: 'node_1',
      component_key: 'apple_object',
      category: 'fruit',
      asset_key: 'red_apple',
      label_en: 'Apple 1',
      label_hi: 'सेब 1',
      position: { x: 40, y: 120 },
      size: { w: 64, h: 64 },
      interactive: true,
      role: 'object',
    },
    {
      id: 'node_2',
      component_key: 'apple_object',
      category: 'fruit',
      asset_key: 'red_apple',
      label_en: 'Apple 2',
      label_hi: 'सेब 2',
      position: { x: 140, y: 120 },
      size: { w: 64, h: 64 },
      interactive: true,
      role: 'object',
    },
    {
      id: 'node_3',
      component_key: 'apple_object',
      category: 'fruit',
      asset_key: 'red_apple',
      label_en: 'Apple 3',
      label_hi: 'सेब 3',
      position: { x: 240, y: 120 },
      size: { w: 64, h: 64 },
      interactive: true,
      role: 'object',
    },
  ]);

  const [selectedNodeId, setSelectedNodeId] = useState<string | null>('node_1');
  const [answerState, setAnswerState] = useState<EditorAnswerState>({
    correct_value: 3,
    mappings: {},
    correct_order: ['node_1', 'node_2', 'node_3'],
    pairs: {},
    target_ids: ['node_1'],
    correct_choice_id: 'node_1',
    math_left: 4,
    math_operator: '+',
    math_right: 3,
  });

  const [miloIntroState, setMiloIntroState] = useState('talking');
  const [miloSuccessState, setMiloSuccessState] = useState('celebrating');
  const [miloFailureState, setMiloFailureState] = useState('encouraging');

  const [centerMode, setCenterMode] = useState<'canvas' | 'preview'>('canvas');
  const [previewLang, setPreviewLang] = useState<'en' | 'hi'>('en');
  const [statusMessage, setStatusMessage] = useState<string>('');
  const [errorMessage, setErrorMessage] = useState<string>('');
  const [saving, setSaving] = useState(false);

  const canvasRef = useRef<HTMLDivElement | null>(null);
  const dragInfoRef = useRef<{
    mode: 'move' | 'resize';
    nodeId: string;
    startX: number;
    startY: number;
    origX: number;
    origY: number;
    origW: number;
    origH: number;
  } | null>(null);

  useEffect(() => {
    async function bootstrapEditor() {
      try {
        const [clsRes, subRes, compRes, tplRes, mediaRes] = await Promise.all([
          apiRequest<SchoolClass[]>('/classes'),
          apiRequest<Subject[]>('/subjects'),
          apiRequest<EditorComponent[]>('/editor-components').catch(() => ({ data: [] as EditorComponent[] })),
          apiRequest<InteractionTemplate[]>('/interaction-templates').catch(() => ({ data: [] as InteractionTemplate[] })),
          apiRequest<QuestionMedia[]>('/media').catch(() => ({ data: [] as QuestionMedia[] })),
        ]);
        setClasses(clsRes.data);
        setSubjects(subRes.data);
        if (!initialQuestionId) {
          if (clsRes.data[0]) setClassId(clsRes.data[0].id);
          if (subRes.data[0]) setSubjectId(subRes.data[0].id);
        }
        if (compRes.data.length > 0) setComponents(compRes.data);
        setTemplates(tplRes.data);
        setMediaLibrary(Array.isArray(mediaRes.data) ? mediaRes.data : []);
      } catch {
        // Keep safe defaults
      }
    }
    bootstrapEditor();
  }, []);

  useEffect(() => {
    if (!classId || !subjectId) return;
    apiRequest<Topic[]>(`/topics?class_id=${classId}&subject_id=${subjectId}`)
      .then((res) => setTopics(res.data))
      .catch(() => setTopics([]));
  }, [classId, subjectId]);

  const compiledConfig = useMemo(
    () => compileInteractionConfig(interactionType, canvasBg, nodes, answerState),
    [interactionType, canvasBg, nodes, answerState]
  );

  // Auto-save draft (debounced)
  useEffect(() => {
    const timer = setTimeout(async () => {
      try {
        const res = await apiRequest<{ id: number }>('/editor-drafts', {
          method: 'POST',
          body: JSON.stringify({
            id: draftId,
            question_id: questionId,
            title: questionTextEn.slice(0, 80) || 'Visual Draft',
            draft_payload: {
              class_id: classId,
              subject_id: subjectId,
              topic_id: topicId || null,
              difficulty,
              questionTextEn,
              questionTextHi,
              nodes,
              answerState,
            },
            interaction_config: compiledConfig,
          }),
        });
        if (!draftId && res.data?.id) {
          setDraftId(res.data.id);
        }
        setStatusMessage(`Draft autosaved at ${new Date().toLocaleTimeString()}`);
      } catch {
        // Silent autosave retry next change
      }
    }, 3500);
    return () => clearTimeout(timer);
  }, [classId, subjectId, topicId, difficulty, questionTextEn, questionTextHi, nodes, answerState, compiledConfig, draftId, questionId]);

  // Pointer drag/resize handlers
  useEffect(() => {
    const handleMove = (e: MouseEvent) => {
      const info = dragInfoRef.current;
      if (!info) return;
      const dx = e.clientX - info.startX;
      const dy = e.clientY - info.startY;
      setNodes((prev) =>
        prev.map((n) => {
          if (n.id !== info.nodeId) return n;
          if (info.mode === 'move') {
            return {
              ...n,
              position: {
                x: Math.max(0, Math.min(300, Math.round(info.origX + dx))),
                y: Math.max(0, Math.min(360, Math.round(info.origY + dy))),
              },
            };
          }
          return {
            ...n,
            size: {
              w: Math.max(36, Math.min(280, Math.round(info.origW + dx))),
              h: Math.max(36, Math.min(240, Math.round(info.origH + dy))),
            },
          };
        })
      );
    };
    const handleUp = () => {
      dragInfoRef.current = null;
    };
    window.addEventListener('mousemove', handleMove);
    window.addEventListener('mouseup', handleUp);
    return () => {
      window.removeEventListener('mousemove', handleMove);
      window.removeEventListener('mouseup', handleUp);
    };
  }, []);

  const selectedNode = useMemo(
    () => nodes.find((n) => n.id === selectedNodeId) || null,
    [nodes, selectedNodeId]
  );

  const addComponent = (comp: Omit<EditorComponent, 'id' | 'prop_schema'>, customMedia?: QuestionMedia) => {
    const id = `node_${Date.now()}_${Math.floor(Math.random() * 1000)}`;
    const props = comp.default_props || {};
    const defaultRole: CanvasNode['role'] =
      comp.category === 'answer_zone'
        ? 'drop_zone'
        : comp.category === 'draggable'
        ? 'draggable'
        : 'object';

    const newNode: CanvasNode = {
      id,
      component_key: comp.component_key,
      category: comp.category,
      asset_key: String(props.asset_key || 'custom_image'),
      label_en: customMedia ? customMedia.original_filename : comp.label_en,
      label_hi: customMedia ? (customMedia.alt_text_hi || comp.label_hi) : comp.label_hi,
      position: { x: 40 + ((nodes.length * 28) % 200), y: 80 + ((nodes.length * 24) % 220) },
      size: { w: Number(props.w || 68), h: Number(props.h || 68) },
      value: props.value !== undefined ? Number(props.value) : undefined,
      interactive: true,
      role: defaultRole,
      media_url: customMedia ? `${process.env.NEXT_PUBLIC_STORAGE_BASE_URL}/${customMedia.file_path}` : undefined,
    };

    setNodes((prev) => {
      const next = [...prev, newNode];
      if (interactionType === 'object_counting') {
        setAnswerState((a) => ({ ...a, correct_value: next.length }));
      }
      return next;
    });
    setSelectedNodeId(id);
  };

  const duplicateSelected = () => {
    if (!selectedNode) return;
    const copy: CanvasNode = {
      ...selectedNode,
      id: `node_${Date.now()}`,
      position: { x: Math.min(280, selectedNode.position.x + 24), y: Math.min(340, selectedNode.position.y + 24) },
    };
    setNodes((prev) => [...prev, copy]);
    setSelectedNodeId(copy.id);
  };

  const removeSelected = () => {
    if (!selectedNode) return;
    setNodes((prev) => prev.filter((n) => n.id !== selectedNode.id));
    setSelectedNodeId(null);
  };

  const hydrateFromConfig = useCallback((slug: InteractionSlug, cfg: Record<string, any>) => {
    setInteractionType(slug);
    if (cfg.canvas?.background) setCanvasBg(cfg.canvas.background);

    const nextNodes: CanvasNode[] = [];
    (cfg.objects || []).forEach((o: any, idx: number) => {
      nextNodes.push({
        id: o.id || `obj_${idx}`,
        component_key: 'apple_object',
        category: 'fruit',
        asset_key: o.asset_key || 'red_apple',
        label_en: o.label_en || 'Object',
        label_hi: o.label_hi || 'वस्तु',
        position: o.position || { x: 40 + idx * 70, y: 120 },
        size: o.size || { w: 64, h: 64 },
        role: 'object',
      });
    });
    (cfg.draggables || []).forEach((d: any, idx: number) => {
      nextNodes.push({
        id: d.id || `drag_${idx}`,
        component_key: 'draggable_card',
        category: 'draggable',
        asset_key: d.asset_key || 'red_apple',
        label_en: d.label_en || 'Item',
        label_hi: d.label_hi || 'वस्तु',
        position: d.position || { x: 35 + idx * 140, y: 60 },
        size: { w: 100, h: 64 },
        role: 'draggable',
      });
    });
    (cfg.drop_zones || []).forEach((z: any, idx: number) => {
      nextNodes.push({
        id: z.id || `zone_${idx}`,
        component_key: 'answer_zone',
        category: 'answer_zone',
        asset_key: 'shape_square',
        label_en: z.label_en || 'Zone',
        label_hi: z.label_hi || 'क्षेत्र',
        position: z.position || { x: 30 + idx * 160, y: 250 },
        size: z.size || { w: 140, h: 100 },
        role: 'drop_zone',
      });
    });
    (cfg.items || []).forEach((it: any, idx: number) => {
      nextNodes.push({
        id: it.id || `seq_${idx}`,
        component_key: 'number_block',
        category: 'number_block',
        asset_key: it.asset_key || 'number_block',
        label_en: it.label_en || String(idx + 1),
        label_hi: it.label_hi || String(idx + 1),
        position: { x: 30 + idx * 80, y: 140 },
        size: { w: 68, h: 68 },
        role: 'sequence_item',
      });
    });
    (cfg.hotspots || []).forEach((h: any, idx: number) => {
      nextNodes.push({
        id: h.id || `spot_${idx}`,
        component_key: 'star_shape',
        category: 'shape',
        asset_key: h.asset_key || 'shape_star',
        label_en: h.label_en || 'Spot',
        label_hi: h.label_hi || 'वस्तु',
        position: h.position || { x: 50 + idx * 100, y: 140 },
        size: h.size || { w: 72, h: 72 },
        role: 'hotspot',
      });
    });
    (cfg.choices || []).forEach((c: any, idx: number) => {
      nextNodes.push({
        id: c.id || `choice_${idx}`,
        component_key: 'apple_object',
        category: 'fruit',
        asset_key: c.asset_key || 'red_apple',
        label_en: c.label_en || 'Choice',
        label_hi: c.label_hi || 'विकल्प',
        position: { x: 50 + idx * 130, y: 160 },
        size: { w: 96, h: 72 },
        role: 'choice',
      });
    });
    (cfg.left_items || []).forEach((l: any, idx: number) => {
      nextNodes.push({
        id: l.id || `left_${idx}`,
        component_key: 'circle_shape',
        category: 'shape',
        asset_key: l.asset_key || 'shape_circle',
        label_en: l.label_en || 'Left',
        label_hi: l.label_hi || 'बायाँ',
        position: { x: 30, y: 80 + idx * 90 },
        size: { w: 120, h: 56 },
        role: 'left_item',
      });
    });
    (cfg.right_items || []).forEach((r: any, idx: number) => {
      nextNodes.push({
        id: r.id || `right_${idx}`,
        component_key: 'text_label',
        category: 'text',
        asset_key: 'custom_image',
        label_en: r.label_en || 'Right',
        label_hi: r.label_hi || 'दायाँ',
        position: { x: 200, y: 80 + idx * 90 },
        size: { w: 120, h: 56 },
        role: 'right_item',
      });
    });

    if (nextNodes.length > 0) {
      setNodes(nextNodes);
      setSelectedNodeId(nextNodes[0].id);
    }

    const ans = cfg.answer || {};
    setAnswerState((prev) => ({
      ...prev,
      correct_value: Number(ans.correct_value ?? prev.correct_value),
      mappings: ans.mappings || {},
      correct_order: ans.correct_order || nextNodes.map((n) => n.id),
      pairs: ans.pairs || {},
      target_ids: ans.target_ids || [],
      correct_choice_id: ans.correct_choice_id || '',
      math_left: Number(cfg.expression?.left ?? prev.math_left),
      math_operator: cfg.expression?.operator ?? prev.math_operator,
      math_right: Number(cfg.expression?.right ?? prev.math_right),
    }));
  }, []);

  useEffect(() => {
    if (!initialQuestionId) return;
    apiRequest<Question>(`/questions/${initialQuestionId}`)
      .then((res) => {
        const q = res.data;
        setQuestionId(q.id);
        setClassId(q.class_id);
        setSubjectId(q.subject_id);
        setTopicId(q.topic_id || '');
        setDifficulty(q.difficulty);
        setPoints(q.points || 20);

        const en = q.translations?.find((t) => t.language_code === 'en');
        const hi = q.translations?.find((t) => t.language_code === 'hi');
        if (en) {
          setQuestionTextEn(en.question_text || '');
          setHintEn(en.hint_text || '');
          setExplanationEn(en.explanation_text || '');
        }
        if (hi) {
          setQuestionTextHi(hi.question_text || '');
          setHintHi(hi.hint_text || '');
          setExplanationHi(hi.explanation_text || '');
        }
        if (q.character_setting) {
          setMiloIntroState(q.character_setting.intro_state || 'talking');
          setMiloSuccessState(q.character_setting.success_state || 'celebrating');
          setMiloFailureState(q.character_setting.failure_state || 'encouraging');
        }
        const cfg = (q.primary_interaction?.config_json || {}) as Record<string, any>;
        const slug = (q.primary_interaction?.interaction_type?.slug ||
          cfg.interaction_type ||
          'object_counting') as InteractionSlug;
        hydrateFromConfig(slug, cfg);
        setStatusMessage(`Loaded Question #${q.id} into Visual Editor`);
      })
      .catch((err: unknown) => {
        setErrorMessage(err instanceof Error ? err.message : 'Failed to load interactive question.');
      });
  }, [initialQuestionId, hydrateFromConfig]);

  const applyTemplate = (tpl: InteractionTemplate) => {
    const cfg = tpl.default_config as Record<string, any>;
    const slug = (tpl.interaction_type?.slug || cfg.interaction_type || 'object_counting') as InteractionSlug;
    hydrateFromConfig(slug, cfg);
    setStatusMessage(`Loaded template: ${tpl.name_en}`);
  };

  const validateBeforeSave = useCallback((): string | null => {
    if (!questionTextEn.trim() || !questionTextHi.trim()) {
      return 'Both English and Hindi question texts are required.';
    }
    if (nodes.length === 0 && interactionType !== 'math_blocks') {
      return 'Add at least one component to the canvas.';
    }
    if (interactionType === 'drag_drop' && Object.keys(answerState.mappings).length === 0) {
      return 'Configure at least one draggable-to-zone mapping in Answer Configuration.';
    }
    if (interactionType === 'object_exploration' && answerState.target_ids.length === 0) {
      return 'Select at least one target hotspot in Answer Configuration.';
    }
    return null;
  }, [questionTextEn, questionTextHi, nodes, interactionType, answerState]);

  const saveQuestion = async (andSubmit = false) => {
    setErrorMessage('');
    const err = validateBeforeSave();
    if (err) {
      setErrorMessage(err);
      return;
    }

    setSaving(true);
    try {
      const payload = {
        class_id: classId,
        subject_id: subjectId,
        topic_id: topicId || null,
        question_type: 'interactive',
        difficulty,
        points,
        translations: {
          en: {
            question_text: questionTextEn,
            hint_text: hintEn,
            explanation_text: explanationEn,
          },
          hi: {
            question_text: questionTextHi,
            hint_text: hintHi,
            explanation_text: explanationHi,
          },
        },
        interaction: {
          interaction_type: interactionType,
          config_json: compiledConfig,
        },
        character_setting: {
          character_slug: 'milo',
          intro_state: miloIntroState,
          success_state: miloSuccessState,
          failure_state: miloFailureState,
          show_character: true,
        },
      };

      const res = questionId
        ? await apiRequest<Question>(`/questions/${questionId}`, {
            method: 'PUT',
            body: JSON.stringify(payload),
          })
        : await apiRequest<Question>('/questions', {
            method: 'POST',
            body: JSON.stringify(payload),
          });

      let saved = res.data;
      setQuestionId(saved.id);

      if (andSubmit) {
        const submitRes = await apiRequest<Question>(`/questions/${saved.id}/submit`, {
          method: 'POST',
          body: JSON.stringify({ comments: 'Submitted from Visual Question Editor' }),
        });
        saved = submitRes.data;
        setStatusMessage(`Question #${saved.id} submitted for admin approval!`);
      } else {
        setStatusMessage(`Draft #${saved.id} saved successfully.`);
      }

      if (onSaved) onSaved(saved);
    } catch (e: unknown) {
      setErrorMessage(e instanceof Error ? e.message : 'Failed to save interactive question.');
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="space-y-4">
      {/* Top Action Bar */}
      <div className="bg-white border border-slate-200 rounded-2xl p-3 sm:px-5 flex flex-wrap items-center justify-between gap-3 shadow-sm">
        <div className="flex flex-wrap items-center gap-2">
          <select
            value={interactionType}
            onChange={(e) => setInteractionType(e.target.value as InteractionSlug)}
            className="rounded-xl border border-slate-300 px-3 py-1.5 text-sm font-medium bg-slate-50"
            aria-label="Interaction Type"
          >
            {INTERACTION_TYPE_OPTIONS.map((t) => (
              <option key={t.slug} value={t.slug}>
                {t.label}
              </option>
            ))}
          </select>

          {templates.length > 0 && (
            <div className="flex items-center gap-1.5">
              <Wand2 className="h-4 w-4 text-indigo-600" />
              <select
                defaultValue=""
                onChange={(e) => {
                  const found = templates.find((t) => t.slug === e.target.value);
                  if (found) applyTemplate(found);
                }}
                className="rounded-xl border border-slate-300 px-3 py-1.5 text-xs font-medium"
                aria-label="Load Template"
              >
                <option value="">Load Template...</option>
                {templates.map((t) => (
                  <option key={t.slug} value={t.slug}>
                    {t.name_en} ({t.name_hi})
                  </option>
                ))}
              </select>
            </div>
          )}
        </div>

        <div className="flex flex-wrap items-center gap-2">
          {statusMessage && <span className="text-xs text-emerald-700 font-medium">{statusMessage}</span>}
          <button
            type="button"
            onClick={() => setCenterMode(centerMode === 'canvas' ? 'preview' : 'canvas')}
            className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl border border-slate-300 bg-white hover:bg-slate-50 text-xs font-semibold text-slate-700"
          >
            {centerMode === 'canvas' ? <Smartphone className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
            {centerMode === 'canvas' ? 'Mobile Preview' : 'Back to Canvas'}
          </button>
          <button
            type="button"
            disabled={saving}
            onClick={() => saveQuestion(false)}
            className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-xl bg-slate-800 hover:bg-slate-900 text-white text-xs font-semibold disabled:opacity-50"
          >
            <Save className="h-4 w-4" />
            Save Draft
          </button>
          <button
            type="button"
            disabled={saving}
            onClick={() => saveQuestion(true)}
            className="inline-flex items-center gap-1.5 px-4 py-1.5 rounded-xl bg-indigo-600 hover:bg-indigo-700 text-white text-xs font-semibold disabled:opacity-50"
          >
            <Send className="h-4 w-4" />
            Submit for Approval
          </button>
        </div>
      </div>

      {errorMessage && (
        <div className="rounded-xl bg-rose-50 border border-rose-200 px-4 py-3 text-sm text-rose-700">
          {errorMessage}
        </div>
      )}

      {/* 3-Panel Studio Layout */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-4 items-start">
        {/* LEFT PANEL: Components & Image Library */}
        <div className="lg:col-span-3 bg-white border border-slate-200 rounded-2xl p-4 space-y-4 max-h-[760px] overflow-y-auto">
          <div>
            <h3 className="text-xs font-bold uppercase tracking-wider text-slate-500 mb-2">
              Components Palette
            </h3>
            <div className="grid grid-cols-2 gap-2">
              {components.map((comp) => {
                const vis = getVisualForAsset(String(comp.default_props?.asset_key || 'custom_image'));
                return (
                  <button
                    key={comp.component_key}
                    type="button"
                    onClick={() => addComponent(comp)}
                    className="flex flex-col items-center gap-1 p-2.5 rounded-xl border border-slate-200 hover:border-indigo-400 hover:bg-indigo-50/40 text-center transition"
                  >
                    <span className="text-xl">{vis.emoji}</span>
                    <span className="text-[11px] font-semibold text-slate-800 leading-tight">
                      {comp.label_en}
                    </span>
                    <span className="text-[10px] text-slate-500">{comp.category}</span>
                  </button>
                );
              })}
            </div>
          </div>

          <div className="border-t border-slate-100 pt-3">
            <h3 className="text-xs font-bold uppercase tracking-wider text-slate-500 mb-2">
              Image & Audio Library
            </h3>
            {mediaLibrary.length === 0 ? (
              <p className="text-xs text-slate-400">Upload assets in Asset Library to insert custom images.</p>
            ) : (
              <div className="space-y-1.5">
                {mediaLibrary.slice(0, 8).map((m) => (
                  <button
                    key={m.id}
                    type="button"
                    onClick={() =>
                      addComponent(
                        {
                          component_key: 'image_card',
                          category: 'image',
                          label_en: m.original_filename,
                          label_hi: m.alt_text_hi || m.original_filename,
                          icon_name: 'image',
                          default_props: { asset_key: 'custom_image', w: 80, h: 80 },
                        },
                        m
                      )
                    }
                    className="w-full flex items-center justify-between px-2.5 py-1.5 rounded-lg border border-slate-200 hover:bg-slate-50 text-xs"
                  >
                    <span className="truncate">{m.original_filename}</span>
                    <Plus className="h-3.5 w-3.5 text-indigo-600 shrink-0" />
                  </button>
                ))}
              </div>
            )}
          </div>
        </div>

        {/* CENTER PANEL: Interactive Canvas / Mobile Preview */}
        <div className="lg:col-span-5 bg-white border border-slate-200 rounded-2xl p-4 flex flex-col items-center">
          <div className="w-full flex items-center justify-between mb-3">
            <div className="flex items-center gap-2">
              <Palette className="h-4 w-4 text-slate-500" />
              <span className="text-xs font-semibold text-slate-700">Canvas Bg:</span>
              {['#FEF3C7', '#EFF6FF', '#ECFDF5', '#F5F3FF', '#FFF7ED'].map((bg) => (
                <button
                  key={bg}
                  type="button"
                  onClick={() => setCanvasBg(bg)}
                  className={`h-5 w-5 rounded-full border ${
                    canvasBg === bg ? 'ring-2 ring-indigo-600 border-white' : 'border-slate-300'
                  }`}
                  style={{ backgroundColor: bg }}
                  aria-label={`Set canvas color ${bg}`}
                />
              ))}
            </div>

            {centerMode === 'preview' ? (
              <div className="flex rounded-lg border border-slate-200 overflow-hidden text-xs">
                <button
                  type="button"
                  onClick={() => setPreviewLang('en')}
                  className={`px-2.5 py-1 font-semibold ${previewLang === 'en' ? 'bg-indigo-600 text-white' : 'bg-white'}`}
                >
                  EN
                </button>
                <button
                  type="button"
                  onClick={() => setPreviewLang('hi')}
                  className={`px-2.5 py-1 font-semibold ${previewLang === 'hi' ? 'bg-indigo-600 text-white' : 'bg-white'}`}
                >
                  HI
                </button>
              </div>
            ) : (
              <div className="flex items-center gap-1.5">
                <button
                  type="button"
                  disabled={!selectedNode}
                  onClick={duplicateSelected}
                  className="p-1.5 rounded-lg border border-slate-200 hover:bg-slate-50 disabled:opacity-40"
                  title="Duplicate selected"
                  aria-label="Duplicate selected"
                >
                  <Copy className="h-3.5 w-3.5" />
                </button>
                <button
                  type="button"
                  disabled={!selectedNode}
                  onClick={removeSelected}
                  className="p-1.5 rounded-lg border border-rose-200 text-rose-600 hover:bg-rose-50 disabled:opacity-40"
                  title="Delete selected"
                  aria-label="Delete selected"
                >
                  <Trash2 className="h-3.5 w-3.5" />
                </button>
              </div>
            )}
          </div>

          {centerMode === 'preview' ? (
            <InteractivePreviewPlayer
              language={previewLang}
              questionText={previewLang === 'hi' ? questionTextHi : questionTextEn}
              hintText={previewLang === 'hi' ? hintHi : hintEn}
              questionType="interactive"
              interactionType={interactionType}
              configJson={compiledConfig}
            />
          ) : (
            <div
              ref={canvasRef}
              className="relative w-[360px] h-[420px] rounded-2xl border-2 border-slate-300 shadow-inner overflow-hidden select-none"
              style={{ backgroundColor: canvasBg }}
            >
              <div className="absolute top-2 left-3 right-3 bg-white/80 rounded-lg px-2.5 py-1.5 text-xs font-semibold text-slate-800 pointer-events-none">
                {questionTextEn}
              </div>

              {nodes.map((node) => {
                const vis = getVisualForAsset(node.asset_key);
                const selected = node.id === selectedNodeId;
                return (
                  <div
                    key={node.id}
                    onMouseDown={(e) => {
                      e.stopPropagation();
                      setSelectedNodeId(node.id);
                      dragInfoRef.current = {
                        mode: 'move',
                        nodeId: node.id,
                        startX: e.clientX,
                        startY: e.clientY,
                        origX: node.position.x,
                        origY: node.position.y,
                        origW: node.size.w,
                        origH: node.size.h,
                      };
                    }}
                    style={{
                      left: node.position.x,
                      top: node.position.y,
                      width: node.size.w,
                      height: node.size.h,
                    }}
                    className={`absolute rounded-xl border-2 flex flex-col items-center justify-center cursor-move transition-shadow ${
                      vis.bg
                    } ${selected ? 'border-indigo-600 ring-2 ring-indigo-300 shadow-md z-10' : vis.border}`}
                  >
                    {node.media_url ? (
                      <img src={node.media_url} alt={node.label_en} className="h-8 w-8 object-contain" />
                    ) : (
                      <span className="text-2xl leading-none">{vis.emoji}</span>
                    )}
                    <span className="text-[10px] font-bold text-slate-800 truncate max-w-full px-1 mt-0.5">
                      {node.label_en}
                    </span>

                    {selected && (
                      <div
                        onMouseDown={(e) => {
                          e.stopPropagation();
                          dragInfoRef.current = {
                            mode: 'resize',
                            nodeId: node.id,
                            startX: e.clientX,
                            startY: e.clientY,
                            origX: node.position.x,
                            origY: node.position.y,
                            origW: node.size.w,
                            origH: node.size.h,
                          };
                        }}
                        className="absolute -bottom-1.5 -right-1.5 h-3.5 w-3.5 rounded-full bg-indigo-600 border-2 border-white cursor-se-resize"
                        title="Drag to resize"
                      />
                    )}
                  </div>
                );
              })}
            </div>
          )}

          <p className="mt-2 text-[11px] text-slate-500">
            Schema v1 auto-generated ({nodes.length} objects). Drag to move, corner handle to resize.
          </p>
        </div>

        {/* RIGHT PANEL: Properties, Bilingual Text, Answer & Milo Settings */}
        <div className="lg:col-span-4 bg-white border border-slate-200 rounded-2xl p-4 space-y-4 max-h-[760px] overflow-y-auto">
          {/* Curriculum & Bilingual Prompt */}
          <div className="space-y-2.5">
            <h3 className="text-xs font-bold uppercase tracking-wider text-slate-500">
              Question Details (EN & HI)
            </h3>
            <div className="grid grid-cols-2 gap-2">
              <select
                value={classId}
                onChange={(e) => setClassId(Number(e.target.value))}
                className="rounded-lg border border-slate-300 px-2.5 py-1.5 text-xs"
              >
                {classes.map((c) => (
                  <option key={c.id} value={c.id}>
                    {c.name_en}
                  </option>
                ))}
              </select>
              <select
                value={subjectId}
                onChange={(e) => setSubjectId(Number(e.target.value))}
                className="rounded-lg border border-slate-300 px-2.5 py-1.5 text-xs"
              >
                {subjects.map((s) => (
                  <option key={s.id} value={s.id}>
                    {s.name_en}
                  </option>
                ))}
              </select>
            </div>
            <div className="grid grid-cols-3 gap-2">
              <select
                value={topicId}
                onChange={(e) => setTopicId(e.target.value ? Number(e.target.value) : '')}
                className="col-span-2 rounded-lg border border-slate-300 px-2.5 py-1.5 text-xs"
              >
                <option value="">Topic (optional)</option>
                {topics.map((t) => (
                  <option key={t.id} value={t.id}>
                    {t.name_en}
                  </option>
                ))}
              </select>
              <select
                value={difficulty}
                onChange={(e) => setDifficulty(e.target.value as Difficulty)}
                className="rounded-lg border border-slate-300 px-2.5 py-1.5 text-xs"
              >
                <option value="easy">Easy</option>
                <option value="medium">Medium</option>
                <option value="hard">Hard</option>
              </select>
            </div>

            <input
              type="text"
              value={questionTextEn}
              onChange={(e) => setQuestionTextEn(e.target.value)}
              placeholder="English Question Text"
              className="w-full rounded-lg border border-slate-300 px-2.5 py-1.5 text-xs"
            />
            <input
              type="text"
              value={questionTextHi}
              onChange={(e) => setQuestionTextHi(e.target.value)}
              placeholder="Hindi Question Text (हिन्दी प्रश्न)"
              className="w-full rounded-lg border border-slate-300 px-2.5 py-1.5 text-xs"
            />
            <div className="grid grid-cols-2 gap-2">
              <input
                type="text"
                value={hintEn}
                onChange={(e) => setHintEn(e.target.value)}
                placeholder="Hint (EN)"
                className="rounded-lg border border-slate-300 px-2.5 py-1.5 text-xs"
              />
              <input
                type="text"
                value={hintHi}
                onChange={(e) => setHintHi(e.target.value)}
                placeholder="Hint (HI)"
                className="rounded-lg border border-slate-300 px-2.5 py-1.5 text-xs"
              />
            </div>
            <div className="grid grid-cols-2 gap-2">
              <input
                type="text"
                value={explanationEn}
                onChange={(e) => setExplanationEn(e.target.value)}
                placeholder="Explanation (EN)"
                className="rounded-lg border border-slate-300 px-2.5 py-1.5 text-xs"
              />
              <input
                type="text"
                value={explanationHi}
                onChange={(e) => setExplanationHi(e.target.value)}
                placeholder="Explanation (HI)"
                className="rounded-lg border border-slate-300 px-2.5 py-1.5 text-xs"
              />
            </div>
          </div>

          {/* Selected Component Properties */}
          {selectedNode && (
            <div className="border-t border-slate-100 pt-3 space-y-2">
              <h3 className="text-xs font-bold uppercase tracking-wider text-indigo-600">
                Component Properties ({selectedNode.id})
              </h3>
              <div className="grid grid-cols-2 gap-2">
                <input
                  type="text"
                  value={selectedNode.label_en}
                  onChange={(e) =>
                    setNodes((prev) =>
                      prev.map((n) => (n.id === selectedNode.id ? { ...n, label_en: e.target.value } : n))
                    )
                  }
                  placeholder="Label EN"
                  className="rounded-lg border border-slate-300 px-2 py-1 text-xs"
                />
                <input
                  type="text"
                  value={selectedNode.label_hi}
                  onChange={(e) =>
                    setNodes((prev) =>
                      prev.map((n) => (n.id === selectedNode.id ? { ...n, label_hi: e.target.value } : n))
                    )
                  }
                  placeholder="Label HI"
                  className="rounded-lg border border-slate-300 px-2 py-1 text-xs"
                />
              </div>
              <div className="grid grid-cols-4 gap-1.5">
                {(['x', 'y'] as const).map((axis) => (
                  <label key={axis} className="text-[10px] text-slate-500">
                    {axis.toUpperCase()}
                    <input
                      type="number"
                      value={selectedNode.position[axis]}
                      onChange={(e) =>
                        setNodes((prev) =>
                          prev.map((n) =>
                            n.id === selectedNode.id
                              ? { ...n, position: { ...n.position, [axis]: Number(e.target.value) } }
                              : n
                          )
                        )
                      }
                      className="w-full rounded border border-slate-300 px-1.5 py-1 text-xs text-slate-900"
                    />
                  </label>
                ))}
                {(['w', 'h'] as const).map((dim) => (
                  <label key={dim} className="text-[10px] text-slate-500">
                    {dim.toUpperCase()}
                    <input
                      type="number"
                      value={selectedNode.size[dim]}
                      onChange={(e) =>
                        setNodes((prev) =>
                          prev.map((n) =>
                            n.id === selectedNode.id
                              ? { ...n, size: { ...n.size, [dim]: Number(e.target.value) } }
                              : n
                          )
                        )
                      }
                      className="w-full rounded border border-slate-300 px-1.5 py-1 text-xs text-slate-900"
                    />
                  </label>
                ))}
              </div>
              <select
                value={selectedNode.role || 'object'}
                onChange={(e) =>
                  setNodes((prev) =>
                    prev.map((n) =>
                      n.id === selectedNode.id ? { ...n, role: e.target.value as CanvasNode['role'] } : n
                    )
                  )
                }
                className="w-full rounded-lg border border-slate-300 px-2 py-1 text-xs"
              >
                <option value="object">Object</option>
                <option value="draggable">Draggable Item</option>
                <option value="drop_zone">Answer Drop Zone</option>
                <option value="sequence_item">Sequence Item</option>
                <option value="left_item">Match Left Item</option>
                <option value="right_item">Match Right Item</option>
                <option value="hotspot">Exploration Hotspot</option>
                <option value="choice">Quiz Choice</option>
                <option value="decoration">Decoration</option>
              </select>
            </div>
          )}

          {/* Answer Configuration */}
          <div className="border-t border-slate-100 pt-3 space-y-2">
            <h3 className="text-xs font-bold uppercase tracking-wider text-slate-500">
              Answer Configuration
            </h3>
            {(interactionType === 'object_counting' || interactionType === 'math_blocks') && (
              <div className="space-y-2">
                {interactionType === 'math_blocks' && (
                  <div className="grid grid-cols-3 gap-2">
                    <input
                      type="number"
                      value={answerState.math_left}
                      onChange={(e) => setAnswerState((a) => ({ ...a, math_left: Number(e.target.value) }))}
                      className="rounded-lg border border-slate-300 px-2 py-1 text-xs"
                    />
                    <select
                      value={answerState.math_operator}
                      onChange={(e) =>
                        setAnswerState((a) => ({ ...a, math_operator: e.target.value as '+' | '-' | '×' | '÷' }))
                      }
                      className="rounded-lg border border-slate-300 px-2 py-1 text-xs"
                    >
                      <option value="+">+</option>
                      <option value="-">-</option>
                      <option value="×">×</option>
                      <option value="÷">÷</option>
                    </select>
                    <input
                      type="number"
                      value={answerState.math_right}
                      onChange={(e) => setAnswerState((a) => ({ ...a, math_right: Number(e.target.value) }))}
                      className="rounded-lg border border-slate-300 px-2 py-1 text-xs"
                    />
                  </div>
                )}
                <label className="block text-xs text-slate-600">
                  Correct Value
                  <input
                    type="number"
                    value={answerState.correct_value}
                    onChange={(e) => setAnswerState((a) => ({ ...a, correct_value: Number(e.target.value) }))}
                    className="mt-1 w-full rounded-lg border border-slate-300 px-2.5 py-1.5 text-xs font-bold"
                  />
                </label>
              </div>
            )}

            {interactionType === 'drag_drop' && (
              <div className="space-y-1.5">
                {nodes
                  .filter((n) => n.role === 'draggable' || n.category !== 'answer_zone')
                  .map((d) => (
                    <div key={d.id} className="flex items-center justify-between gap-2 text-xs">
                      <span className="truncate">{d.label_en}</span>
                      <select
                        value={answerState.mappings[d.id] || ''}
                        onChange={(e) =>
                          setAnswerState((a) => ({
                            ...a,
                            mappings: { ...a.mappings, [d.id]: e.target.value },
                          }))
                        }
                        className="rounded border border-slate-300 px-2 py-1 text-xs"
                      >
                        <option value="">Select zone...</option>
                        {nodes
                          .filter((z) => z.role === 'drop_zone' || z.category === 'answer_zone')
                          .map((z) => (
                            <option key={z.id} value={z.id}>
                              {z.label_en}
                            </option>
                          ))}
                      </select>
                    </div>
                  ))}
              </div>
            )}

            {interactionType === 'object_exploration' && (
              <div className="space-y-1">
                {nodes.map((n) => (
                  <label key={n.id} className="flex items-center gap-2 text-xs">
                    <input
                      type="checkbox"
                      checked={answerState.target_ids.includes(n.id)}
                      onChange={(e) =>
                        setAnswerState((a) => ({
                          ...a,
                          target_ids: e.target.checked
                            ? [...a.target_ids, n.id]
                            : a.target_ids.filter((id) => id !== n.id),
                        }))
                      }
                    />
                    <span>Target: {n.label_en}</span>
                  </label>
                ))}
              </div>
            )}

            {interactionType === 'character_quiz' && (
              <select
                value={answerState.correct_choice_id}
                onChange={(e) => setAnswerState((a) => ({ ...a, correct_choice_id: e.target.value }))}
                className="w-full rounded-lg border border-slate-300 px-2 py-1.5 text-xs"
              >
                <option value="">Select Correct Choice...</option>
                {nodes.map((n) => (
                  <option key={n.id} value={n.id}>
                    {n.label_en}
                  </option>
                ))}
              </select>
            )}

            {interactionType === 'interactive_matching' && (
              <div className="space-y-1.5">
                {nodes
                  .filter((n) => n.role === 'left_item')
                  .map((l) => (
                    <div key={l.id} className="flex items-center justify-between gap-2 text-xs">
                      <span className="truncate">{l.label_en}</span>
                      <select
                        value={answerState.pairs[l.id] || ''}
                        onChange={(e) =>
                          setAnswerState((a) => ({
                            ...a,
                            pairs: { ...a.pairs, [l.id]: e.target.value },
                          }))
                        }
                        className="rounded border border-slate-300 px-2 py-1 text-xs"
                      >
                        <option value="">Match right item...</option>
                        {nodes
                          .filter((r) => r.role === 'right_item')
                          .map((r) => (
                            <option key={r.id} value={r.id}>
                              {r.label_en}
                            </option>
                          ))}
                      </select>
                    </div>
                  ))}
              </div>
            )}

            {interactionType === 'sequence_puzzle' && (
              <div className="space-y-1">
                <p className="text-[11px] text-slate-500">Order sequence (top = first):</p>
                {answerState.correct_order.map((id, idx) => {
                  const node = nodes.find((n) => n.id === id);
                  if (!node) return null;
                  return (
                    <div key={id} className="flex items-center justify-between text-xs bg-slate-50 rounded px-2 py-1">
                      <span>#{idx + 1} {node.label_en}</span>
                      <div className="flex gap-1">
                        <button
                          type="button"
                          disabled={idx === 0}
                          onClick={() => {
                            const next = [...answerState.correct_order];
                            [next[idx - 1], next[idx]] = [next[idx], next[idx - 1]];
                            setAnswerState((a) => ({ ...a, correct_order: next }));
                          }}
                          className="px-1.5 py-0.5 rounded border bg-white disabled:opacity-30"
                        >
                          ↑
                        </button>
                        <button
                          type="button"
                          disabled={idx === answerState.correct_order.length - 1}
                          onClick={() => {
                            const next = [...answerState.correct_order];
                            [next[idx], next[idx + 1]] = [next[idx + 1], next[idx]];
                            setAnswerState((a) => ({ ...a, correct_order: next }));
                          }}
                          className="px-1.5 py-0.5 rounded border bg-white disabled:opacity-30"
                        >
                          ↓
                        </button>
                      </div>
                    </div>
                  );
                })}
              </div>
            )}
          </div>

          {/* Milo Character Settings */}
          <div className="border-t border-slate-100 pt-3 space-y-2">
            <h3 className="text-xs font-bold uppercase tracking-wider text-slate-500">
              Milo Character & Animation
            </h3>
            <div className="grid grid-cols-3 gap-2">
              <label className="text-[10px] text-slate-500">
                Intro
                <select
                  value={miloIntroState}
                  onChange={(e) => setMiloIntroState(e.target.value)}
                  className="mt-0.5 w-full rounded border border-slate-300 px-1.5 py-1 text-xs text-slate-800"
                >
                  <option value="talking">Talking</option>
                  <option value="wave">Wave</option>
                  <option value="happy">Happy</option>
                </select>
              </label>
              <label className="text-[10px] text-slate-500">
                Success
                <select
                  value={miloSuccessState}
                  onChange={(e) => setMiloSuccessState(e.target.value)}
                  className="mt-0.5 w-full rounded border border-slate-300 px-1.5 py-1 text-xs text-slate-800"
                >
                  <option value="celebrating">Celebrating</option>
                  <option value="happy">Happy</option>
                </select>
              </label>
              <label className="text-[10px] text-slate-500">
                Retry
                <select
                  value={miloFailureState}
                  onChange={(e) => setMiloFailureState(e.target.value)}
                  className="mt-0.5 w-full rounded border border-slate-300 px-1.5 py-1 text-xs text-slate-800"
                >
                  <option value="encouraging">Encouraging</option>
                  <option value="thinking">Thinking</option>
                </select>
              </label>
            </div>
            <label className="block text-[10px] text-slate-500">
              Points
              <input
                type="number"
                value={points}
                onChange={(e) => setPoints(Number(e.target.value))}
                className="mt-0.5 w-24 rounded border border-slate-300 px-2 py-1 text-xs text-slate-900"
              />
            </label>
          </div>
        </div>
      </div>
    </div>
  );
}
