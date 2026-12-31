<?php

namespace App\Http\Controllers\Admin;

use App\Helpers\ApiResponse;
use App\Http\Controllers\Controller;
use App\Http\Requests\Academic\ClassRequest;
use App\Http\Requests\Academic\SubjectRequest;
use App\Http\Requests\Academic\TopicRequest;
use App\Models\SchoolClass;
use App\Models\Subject;
use App\Models\Topic;
use App\Services\AcademicService;

class AcademicManagementController extends Controller
{
    /** @var AcademicService */
    protected $academicService;

    public function __construct(AcademicService $academicService)
    {
        $this->academicService = $academicService;
    }

    public function storeClass(ClassRequest $request)
    {
        $schoolClass = $this->academicService->createClass($request->validated(), $request->user()->id);

        return ApiResponse::success($schoolClass, 'Class created.', 201);
    }

    public function updateClass(ClassRequest $request, SchoolClass $schoolClass)
    {
        $updated = $this->academicService->updateClass($schoolClass, $request->validated(), $request->user()->id);

        return ApiResponse::success($updated, 'Class updated.');
    }

    public function storeSubject(SubjectRequest $request)
    {
        $subject = $this->academicService->createSubject($request->validated(), $request->user()->id);

        return ApiResponse::success($subject, 'Subject created.', 201);
    }

    public function updateSubject(SubjectRequest $request, Subject $subject)
    {
        $updated = $this->academicService->updateSubject($subject, $request->validated(), $request->user()->id);

        return ApiResponse::success($updated, 'Subject updated.');
    }

    public function storeTopic(TopicRequest $request)
    {
        $topic = $this->academicService->createTopic($request->validated(), $request->user()->id);

        return ApiResponse::success($topic, 'Topic created.', 201);
    }

    public function updateTopic(TopicRequest $request, Topic $topic)
    {
        $updated = $this->academicService->updateTopic($topic, $request->validated(), $request->user()->id);

        return ApiResponse::success($updated, 'Topic updated.');
    }
}
