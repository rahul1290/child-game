<?php

use App\Models\AppRelease;
use App\Models\Question;
use App\Models\User;
use App\Services\ApprovalService;
use App\Services\PublishingService;
use Illuminate\Database\Seeder;

class InitialReleaseSeeder extends Seeder
{
    public function run()
    {
        if (AppRelease::where('status', AppRelease::STATUS_PUBLISHED)->exists()) {
            return;
        }

        $admin = User::where('primary_role', User::ROLE_ADMIN)->firstOrFail();

        /** @var ApprovalService $approvalService */
        $approvalService = app(ApprovalService::class);
        /** @var PublishingService $publishingService */
        $publishingService = app(PublishingService::class);

        $draftQuestions = Question::where('status', Question::STATUS_DRAFT)->get();
        if ($draftQuestions->isEmpty()) {
            return;
        }

        foreach ($draftQuestions as $question) {
            $question->update(['status' => Question::STATUS_PENDING]);
            $approvalService->approve($question->fresh(), $admin, 'Initial curriculum seed approval');
        }

        $publishingService->publishRelease($admin, [], 'Initial Curriculum Release v1 (60 bilingual questions)');
    }
}
