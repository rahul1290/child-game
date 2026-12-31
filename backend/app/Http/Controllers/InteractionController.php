<?php

namespace App\Http\Controllers;

use App\Helpers\ApiResponse;
use App\Models\EditorComponent;
use App\Models\InteractionTemplate;
use App\Models\InteractionType;
use App\Models\Question;
use App\Models\QuestionEditorDraft;
use App\Services\QuestionService;
use Illuminate\Http\Request;

class InteractionController extends Controller
{
    /** @var QuestionService */
    protected $questionService;

    public function __construct(QuestionService $questionService)
    {
        $this->questionService = $questionService;
    }

    public function types()
    {
        $types = InteractionType::query()
            ->where('is_active', true)
            ->with(['templates' => function ($q) {
                $q->where('is_active', true);
            }, 'components'])
            ->get();

        return ApiResponse::success($types, 'Interaction types retrieved.');
    }

    public function templates(Request $request)
    {
        $query = InteractionTemplate::query()
            ->where('is_active', true)
            ->with('interactionType');

        if ($request->filled('interaction_type')) {
            $slug = $request->input('interaction_type');
            $query->whereHas('interactionType', function ($q) use ($slug) {
                $q->where('slug', $slug);
            });
        }

        return ApiResponse::success($query->get(), 'Interaction templates retrieved.');
    }

    public function editorComponents()
    {
        $components = EditorComponent::query()
            ->where('is_active', true)
            ->orderBy('sort_order')
            ->get();

        return ApiResponse::success($components, 'Editor components retrieved.');
    }

    public function storeOrUpdateForQuestion(Request $request, Question $question)
    {
        $this->authorize('update', $question);

        $validated = $request->validate([
            'interaction_type' => 'required|string|max:60',
            'template_slug' => 'nullable|string|max:80',
            'interaction_template_id' => 'nullable|integer|exists:interaction_templates,id',
            'config_json' => 'required|array',
        ]);

        $interaction = $this->questionService->upsertPrimaryInteraction($question, $validated);
        $question->update(['is_interactive' => true, 'question_type' => Question::TYPE_INTERACTIVE]);

        return ApiResponse::success(
            $interaction->load(['interactionType', 'template']),
            'Question interaction saved.',
            $request->isMethod('POST') ? 201 : 200
        );
    }

    public function listEditorDrafts(Request $request)
    {
        $drafts = QuestionEditorDraft::query()
            ->where('user_id', $request->user()->id)
            ->orderByDesc('last_autosaved_at')
            ->limit(25)
            ->get();

        return ApiResponse::success($drafts, 'Editor drafts retrieved.');
    }

    public function autosaveEditorDraft(Request $request)
    {
        $validated = $request->validate([
            'id' => 'nullable|integer|exists:question_editor_drafts,id',
            'question_id' => 'nullable|integer|exists:questions,id',
            'title' => 'nullable|string|max:191',
            'draft_payload' => 'required|array',
            'interaction_config' => 'nullable|array',
        ]);

        $attributes = [
            'user_id' => $request->user()->id,
        ];

        if (!empty($validated['id'])) {
            $attributes['id'] = (int) $validated['id'];
        } elseif (!empty($validated['question_id'])) {
            $attributes['question_id'] = (int) $validated['question_id'];
        }

        $draft = QuestionEditorDraft::updateOrCreate(
            $attributes,
            [
                'question_id' => $validated['question_id'] ?? null,
                'title' => $validated['title'] ?? 'Untitled Question Draft',
                'draft_payload' => $validated['draft_payload'],
                'interaction_config' => $validated['interaction_config'] ?? null,
                'last_autosaved_at' => now(),
            ]
        );

        return ApiResponse::success($draft, 'Editor draft autosaved.');
    }
}
