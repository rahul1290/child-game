<?php

namespace App\Http\Controllers;

use App\Helpers\ApiResponse;
use App\Services\AcademicService;
use Illuminate\Http\Request;

class AcademicController extends Controller
{
    /** @var AcademicService */
    protected $academicService;

    public function __construct(AcademicService $academicService)
    {
        $this->academicService = $academicService;
    }

    public function classes(Request $request)
    {
        $onlyActive = !$request->boolean('include_inactive', false);
        $classes = $this->academicService->listClasses($onlyActive);

        return ApiResponse::success($classes, 'Classes retrieved.');
    }

    public function subjects(Request $request)
    {
        $onlyActive = !$request->boolean('include_inactive', false);
        $subjects = $this->academicService->listSubjects($onlyActive);

        return ApiResponse::success($subjects, 'Subjects retrieved.');
    }

    public function topics(Request $request)
    {
        $onlyActive = !$request->boolean('include_inactive', false);
        $topics = $this->academicService->listTopics($request->only(['class_id', 'subject_id']), $onlyActive);

        return ApiResponse::success($topics, 'Topics retrieved.');
    }
}
