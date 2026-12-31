import React from 'react';
import { describe, expect, it, vi, beforeEach } from 'vitest';
import { cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react';
import { VisualQuestionEditor } from '@/components/editor/VisualQuestionEditor';
import { VisualActivityEditor } from '@/components/activities/VisualActivityEditor';
import { compileInteractionConfig } from '@/components/editor/component-registry';
import { LoginForm } from '@/components/auth/LoginForm';
import { AuthProvider } from '@/lib/auth-context';

vi.mock('next/navigation', () => ({
  useRouter: () => ({ push: vi.fn(), replace: vi.fn() }),
  usePathname: () => '/teacher/editor',
}));

describe('Admin & Teacher Dashboard + Visual Editor', () => {
  beforeEach(() => {
    cleanup();
    vi.restoreAllMocks();
    window.localStorage.clear();
    global.fetch = vi.fn().mockImplementation((url: string) => {
      if (url.includes('/classes')) {
        return Promise.resolve(
          new Response(JSON.stringify({ success: true, data: [{ id: 1, name_en: 'Class 1', name_hi: 'कक्षा 1' }] }))
        );
      }
      if (url.includes('/subjects')) {
        return Promise.resolve(
          new Response(JSON.stringify({ success: true, data: [{ id: 1, name_en: 'Mathematics', name_hi: 'गणित' }] }))
        );
      }
      if (url.includes('/auth/login')) {
        return Promise.resolve(
          new Response(
            JSON.stringify({
              success: true,
              data: { token: 'tok-123', user: { id: 2, name: 'Teacher', primary_role: 'teacher', is_active: true } },
            })
          )
        );
      }
      return Promise.resolve(new Response(JSON.stringify({ success: true, data: [] })));
    }) as unknown as typeof fetch;
  });

  it('compiles schema_version 1 JSON for interactive questions', () => {
    const config = compileInteractionConfig(
      'object_counting',
      '#FEF3C7',
      [
        {
          id: 'a1',
          component_key: 'apple_object',
          category: 'fruit',
          asset_key: 'red_apple',
          label_en: 'Apple',
          label_hi: 'सेब',
          position: { x: 40, y: 120 },
          size: { w: 64, h: 64 },
        },
      ],
      {
        correct_value: 1,
        mappings: {},
        correct_order: [],
        pairs: {},
        target_ids: [],
        correct_choice_id: '',
        math_left: 2,
        math_operator: '+',
        math_right: 3,
      }
    );

    expect(config.schema_version).toBe(1);
    expect(config.interaction_type).toBe('object_counting');
    expect((config.answer as { correct_value: number }).correct_value).toBe(1);
  });

  it('supports adding, duplicating, previewing, and submitting in VisualQuestionEditor', async () => {
    global.fetch = vi.fn().mockImplementation((url: string, init?: RequestInit) => {
      if (url.includes('/classes')) {
        return Promise.resolve(new Response(JSON.stringify({ success: true, data: [{ id: 1, name_en: 'Class 1' }] })));
      }
      if (url.includes('/subjects')) {
        return Promise.resolve(new Response(JSON.stringify({ success: true, data: [{ id: 1, name_en: 'Math' }] })));
      }
      if (url.includes('/questions') && init?.method === 'POST' && !url.includes('/submit')) {
        return Promise.resolve(new Response(JSON.stringify({ success: true, data: { id: 99, status: 'draft' } })));
      }
      if (url.includes('/questions/99/submit')) {
        return Promise.resolve(new Response(JSON.stringify({ success: true, data: { id: 99, status: 'pending' } })));
      }
      return Promise.resolve(new Response(JSON.stringify({ success: true, data: [] })));
    }) as unknown as typeof fetch;

    render(<VisualQuestionEditor />);

    // Add a Mango component from left palette
    const mangoBtn = await screen.findByText('Mango');
    fireEvent.click(mangoBtn);
    expect(screen.getByText(/Schema v1 auto-generated \(4 objects\)/)).toBeInTheDocument();

    // Duplicate selected component
    fireEvent.click(screen.getByLabelText('Duplicate selected'));
    expect(screen.getByText(/Schema v1 auto-generated \(5 objects\)/)).toBeInTheDocument();

    // Switch to Mobile Preview mode
    fireEvent.click(screen.getByText('Mobile Preview'));
    expect(screen.getByText(/Mobile Preview \(EN\)/)).toBeInTheDocument();

    // Submit for approval
    fireEvent.click(screen.getByText('Submit for Approval'));
    await waitFor(() => {
      expect(screen.getByText(/Question #99 submitted for admin approval!/)).toBeInTheDocument();
    });
  });

  it('rejects non-admin user on admin LoginForm', async () => {
    render(
      <AuthProvider>
        <LoginForm portal="admin" />
      </AuthProvider>
    );

    fireEvent.change(screen.getByPlaceholderText('admin@kidslearning.local'), {
      target: { value: 'teacher@kidslearning.local' },
    });
    fireEvent.change(screen.getByPlaceholderText('••••••••'), {
      target: { value: 'Secret123!' },
    });
    fireEvent.click(screen.getByText('Sign In'));

    await waitFor(() => {
      expect(screen.getByText(/does not have Administrator access/i)).toBeInTheDocument();
    });
  });

  it('hydrates existing activity, adds palette items, previews, and saves in VisualActivityEditor', async () => {
    global.fetch = vi.fn().mockImplementation((url: string, init?: RequestInit) => {
      if (url.includes('/learning-worlds')) {
        return Promise.resolve(new Response(JSON.stringify({ success: true, data: [{ id: 1, slug: 'color-world', name_en: 'Color World', name_hi: 'रंगों की दुनिया' }] })));
      }
      if (url.includes('/activity-types')) {
        return Promise.resolve(new Response(JSON.stringify({ success: true, data: [{ id: 4, slug: 'find_color', name_en: 'Find Color' }] })));
      }
      if (url.includes('/activities/7') && (!init?.method || init.method === 'GET')) {
        return Promise.resolve(
          new Response(
            JSON.stringify({
              success: true,
              data: {
                id: 7,
                learning_world_id: 1,
                activity_type_id: 4,
                age_group: '2-3',
                difficulty: 'easy',
                stars_reward: 2,
                status: 'draft',
                translations: [
                  { language_code: 'en', title: 'Find Blue Whale', instruction_text: 'Tap blue!' },
                  { language_code: 'hi', title: 'नीली व्हेल', instruction_text: 'नीली व्हेल चुनें!' },
                ],
                configuration: {
                  config_json: {
                    schema_version: 1,
                    activity_type: 'find_color',
                    choices: [{ id: 'whale', emoji: '🐳', label_en: 'Blue Whale', label_hi: 'नीली व्हेल', color_hex: '#3B82F6' }],
                  },
                },
                answer: { answer_type: 'choice', answer_json: { correct_id: 'whale' } },
              },
            })
          )
        );
      }
      if (url.includes('/activities/7') && init?.method === 'PUT') {
        return Promise.resolve(new Response(JSON.stringify({ success: true, data: { id: 7, status: 'draft' } })));
      }
      return Promise.resolve(new Response(JSON.stringify({ success: true, data: [] })));
    }) as unknown as typeof fetch;

    render(<VisualActivityEditor role="admin" activityId={7} />);

    // Waits for existing activity hydration
    expect(await screen.findByDisplayValue('Find Blue Whale')).toBeInTheDocument();
    expect(screen.getByText(/Selected:.*Blue Whale/)).toBeInTheDocument();

    // Add palette item & toggle Mobile Preview
    fireEvent.click(screen.getByText('Lion'));
    fireEvent.click(screen.getByText('Mobile Preview'));
    expect(screen.getByText('Find Blue Whale')).toBeInTheDocument();

    // Save Draft calls PUT /activities/7
    fireEvent.click(screen.getByText('Save Draft'));
    await waitFor(() => {
      expect(screen.getByText(/Activity #7 draft saved!/)).toBeInTheDocument();
    });
  });
});
