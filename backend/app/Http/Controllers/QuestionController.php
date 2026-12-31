<?php

namespace App\Http\Controllers;

use App\Helpers\ApiResponse;
use App\Http\Requests\Question\QuestionRequest;
use App\Models\Question;
use App\Repositories\QuestionRepository;
use App\Services\QuestionEvaluationService;
use App\Services\QuestionService;
use Illuminate\Http\Request;

class QuestionController extends Controller
{
    /** @var QuestionService */
    protected $questionService;

    /** @var QuestionRepository */
    protected $questionRepository;

    /** @var QuestionEvaluationService */
    protected $evaluationService;

    public function __construct(
        QuestionService $questionService,
        QuestionRepository $questionRepository,
        QuestionEvaluationService $evaluationService
    ) {
        $this->questionService = $questionService;
        $this->questionRepository = $questionRepository;
        $this->evaluationService = $evaluationService;
    }

    public function index(Request $request)
    {
        $this->authorize('viewAny', Question::class);

        $paginator = $this->questionService->listForUser(
            $request->user(),
            $request->only([
                'class_id',
                'subject_id',
                'topic_id',
                'question_type',
                'difficulty',
                'status',
                'is_interactive',
                'created_by',
                'search',
                'sort_by',
                'sort_dir',
                'per_page',
                'scope',
            ])
        );

        return ApiResponse::paginated($paginator, null, 'Questions retrieved.');
    }

    public function store(QuestionRequest $request)
    {
        $this->authorize('create', Question::class);

        $question = $this->questionService->create($request->validated(), $request->user());

        return ApiResponse::success($question, 'Question created.', 201);
    }

    public function show(Question $question)
    {
        $this->authorize('view', $question);

        return ApiResponse::success($this->questionRepository->loadFull($question), 'Question details retrieved.');
    }

    public function update(QuestionRequest $request, Question $question)
    {
        $this->authorize('update', $question);

        $updated = $this->questionService->update($question, $request->validated(), $request->user());

        return ApiResponse::success($updated, 'Question updated.');
    }

    public function destroy(Request $request, Question $question)
    {
        $this->authorize('delete', $question);

        $this->questionService->delete($question, $request->user());

        return ApiResponse::success(null, 'Question deleted.');
    }

    public function submit(Request $request, Question $question)
    {
        $this->authorize('submit', $question);

        $submitted = $this->questionService->submitForApproval(
            $question,
            $request->user(),
            $request->input('comments')
        );

        return ApiResponse::success($submitted, 'Question submitted for approval.');
    }

    public function preview(Request $request, Question $question)
    {
        $this->authorize('view', $question);

        $language = $request->input('language', 'en');
        $payload = $this->questionService->buildPreviewPayload($question, $language, true);

        if ($request->has('test_answer') && is_array($request->input('test_answer'))) {
            $payload['test_evaluation'] = $this->evaluationService->evaluate(
                $question,
                $request->input('test_answer')
            );
        }

        return ApiResponse::success($payload, 'Question preview generated.');
    }

    public function bulkImport(Request $request)
    {
        $this->authorize('create', Question::class);

        $validated = $request->validate([
            'questions' => 'required|array|min:1|max:50',
        ]);

        $created = [];
        $errors = [];

        foreach ($validated['questions'] as $index => $item) {
            try {
                $formRequest = QuestionRequest::create('/api/v1/questions', 'POST', $item);
                $formRequest->setUserResolver(function () use ($request) {
                    return $request->user();
                });
                $validator = app('validator')->make($item, (new QuestionRequest())->rules());
                if ($validator->fails()) {
                    $errors[] = ['index' => $index, 'errors' => $validator->errors()->toArray()];
                    continue;
                }
                $created[] = $this->questionService->create($item, $request->user())->id;
            } catch (\Throwable $e) {
                $errors[] = ['index' => $index, 'message' => $e->getMessage()];
            }
        }

        return ApiResponse::success([
            'imported_count' => count($created),
            'created_ids' => $created,
            'failed' => $errors,
        ], 'Bulk import processed.', count($created) > 0 ? 201 : 422);
    }
}
