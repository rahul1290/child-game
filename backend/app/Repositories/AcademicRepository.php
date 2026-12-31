<?php

namespace App\Repositories;

use App\Models\SchoolClass;
use App\Models\Subject;
use App\Models\Topic;

class AcademicRepository
{
    public function getClasses($onlyActive = true)
    {
        $query = SchoolClass::query()->orderBy('sort_order')->orderBy('grade_number');

        if ($onlyActive) {
            $query->where('is_active', true);
        }

        return $query->get();
    }

    public function getSubjects($onlyActive = true)
    {
        $query = Subject::query()->orderBy('sort_order')->orderBy('id');

        if ($onlyActive) {
            $query->where('is_active', true);
        }

        return $query->get();
    }

    public function getTopics(array $filters = [], $onlyActive = true)
    {
        $query = Topic::query()
            ->with(['schoolClass', 'subject'])
            ->orderBy('sort_order')
            ->orderBy('id');

        if ($onlyActive) {
            $query->where('is_active', true);
        }

        if (!empty($filters['class_id'])) {
            $query->where('class_id', (int) $filters['class_id']);
        }

        if (!empty($filters['subject_id'])) {
            $query->where('subject_id', (int) $filters['subject_id']);
        }

        return $query->get();
    }
}
