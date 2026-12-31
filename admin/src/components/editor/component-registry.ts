import { InteractionSlug } from '@/types/api';

export interface CanvasNode {
  id: string;
  component_key: string;
  category: string;
  asset_key: string;
  label_en: string;
  label_hi: string;
  position: { x: number; y: number };
  size: { w: number; h: number };
  color?: string;
  value?: number;
  interactive?: boolean;
  role?: 'object' | 'draggable' | 'drop_zone' | 'sequence_item' | 'left_item' | 'right_item' | 'hotspot' | 'choice' | 'decoration';
  media_url?: string;
}

export interface VisualAssetVisual {
  emoji: string;
  bg: string;
  border: string;
}

export const ASSET_VISUALS: Record<string, VisualAssetVisual> = {
  red_apple: { emoji: '🍎', bg: 'bg-rose-50', border: 'border-rose-300' },
  mango: { emoji: '🥭', bg: 'bg-amber-50', border: 'border-amber-300' },
  lion: { emoji: '🦁', bg: 'bg-orange-50', border: 'border-orange-300' },
  elephant: { emoji: '🐘', bg: 'bg-sky-50', border: 'border-sky-300' },
  shape_circle: { emoji: '🔵', bg: 'bg-blue-50', border: 'border-blue-300' },
  shape_triangle: { emoji: '🔺', bg: 'bg-amber-50', border: 'border-amber-300' },
  shape_star: { emoji: '⭐', bg: 'bg-yellow-50', border: 'border-yellow-300' },
  shape_square: { emoji: '🟦', bg: 'bg-indigo-50', border: 'border-indigo-300' },
  number_block: { emoji: '🔢', bg: 'bg-indigo-50', border: 'border-indigo-400' },
  candy: { emoji: '🍬', bg: 'bg-pink-50', border: 'border-pink-300' },
  milo: { emoji: '🦉', bg: 'bg-violet-50', border: 'border-violet-400' },
  audio: { emoji: '🔊', bg: 'bg-teal-50', border: 'border-teal-300' },
  custom_image: { emoji: '🖼️', bg: 'bg-slate-50', border: 'border-slate-300' },
};

export function getVisualForAsset(assetKey?: string): VisualAssetVisual {
  if (!assetKey) return ASSET_VISUALS.custom_image;
  return ASSET_VISUALS[assetKey] || ASSET_VISUALS.custom_image;
}

export interface EditorAnswerState {
  correct_value: number;
  mappings: Record<string, string>;
  correct_order: string[];
  pairs: Record<string, string>;
  target_ids: string[];
  correct_choice_id: string;
  math_left: number;
  math_operator: '+' | '-' | '×' | '÷';
  math_right: number;
}

/**
 * Compile visual canvas nodes + answer configuration into the exact shared v1 interaction schema
 * consumed by both the Next.js preview player and the Flutter renderers.
 */
export function compileInteractionConfig(
  interactionType: InteractionSlug,
  canvasBackground: string,
  nodes: CanvasNode[],
  answerState: EditorAnswerState
): Record<string, unknown> {
  const base = {
    schema_version: 1,
    interaction_type: interactionType,
    renderer_version: 1,
    canvas: {
      background: canvasBackground,
      width: 360,
      height: 420,
    },
  };

  switch (interactionType) {
    case 'object_counting': {
      const objects = nodes.filter((n) => n.role !== 'decoration');
      return {
        ...base,
        objects: objects.map((n) => ({
          id: n.id,
          asset_key: n.asset_key,
          label_en: n.label_en,
          label_hi: n.label_hi,
          position: n.position,
          size: n.size,
          interactive: n.interactive ?? true,
          media_url: n.media_url,
        })),
        answer: {
          type: 'number',
          correct_value: Number(answerState.correct_value || objects.length),
        },
      };
    }

    case 'drag_drop': {
      const draggables = nodes.filter((n) => n.role === 'draggable' || n.category !== 'answer_zone');
      const dropZones = nodes.filter((n) => n.role === 'drop_zone' || n.category === 'answer_zone');
      return {
        ...base,
        draggables: draggables.map((n) => ({
          id: n.id,
          asset_key: n.asset_key,
          label_en: n.label_en,
          label_hi: n.label_hi,
          position: n.position,
          size: n.size,
        })),
        drop_zones: dropZones.map((n) => ({
          id: n.id,
          label_en: n.label_en,
          label_hi: n.label_hi,
          position: n.position,
          size: n.size,
        })),
        answer: {
          type: 'mappings',
          mappings: answerState.mappings,
        },
      };
    }

    case 'sequence_puzzle': {
      const items = nodes.map((n) => ({
        id: n.id,
        asset_key: n.asset_key,
        label_en: n.label_en,
        label_hi: n.label_hi,
        position: n.position,
        size: n.size,
      }));
      const validIds = items.map((i) => i.id);
      const order = answerState.correct_order.filter((id) => validIds.includes(id));
      validIds.forEach((id) => {
        if (!order.includes(id)) order.push(id);
      });
      return {
        ...base,
        items,
        answer: {
          type: 'order',
          correct_order: order,
        },
      };
    }

    case 'interactive_matching': {
      const leftItems = nodes.filter((n) => n.role === 'left_item');
      const rightItems = nodes.filter((n) => n.role === 'right_item');
      return {
        ...base,
        left_items: leftItems.map((n) => ({
          id: n.id,
          asset_key: n.asset_key,
          label_en: n.label_en,
          label_hi: n.label_hi,
        })),
        right_items: rightItems.map((n) => ({
          id: n.id,
          asset_key: n.asset_key,
          label_en: n.label_en,
          label_hi: n.label_hi,
        })),
        answer: {
          type: 'pairs',
          pairs: answerState.pairs,
        },
      };
    }

    case 'object_exploration': {
      const hotspots = nodes.map((n) => ({
        id: n.id,
        asset_key: n.asset_key,
        label_en: n.label_en,
        label_hi: n.label_hi,
        position: n.position,
        size: n.size,
      }));
      return {
        ...base,
        hotspots,
        answer: {
          type: 'selection',
          target_ids: answerState.target_ids,
        },
      };
    }

    case 'math_blocks': {
      return {
        ...base,
        expression: {
          left: answerState.math_left,
          operator: answerState.math_operator,
          right: answerState.math_right,
        },
        blocks: nodes.map((n) => ({
          id: n.id,
          value: n.value ?? 1,
          color: n.color ?? '#4F46E5',
          position: n.position,
        })),
        answer: {
          type: 'number',
          correct_value: answerState.correct_value,
        },
      };
    }

    case 'character_quiz': {
      const choices = nodes.filter((n) => n.asset_key !== 'milo');
      return {
        ...base,
        character_slug: 'milo',
        choices: choices.map((n) => ({
          id: n.id,
          asset_key: n.asset_key,
          label_en: n.label_en,
          label_hi: n.label_hi,
        })),
        answer: {
          type: 'choice',
          correct_choice_id: answerState.correct_choice_id || choices[0]?.id || '',
        },
      };
    }
  }
}
