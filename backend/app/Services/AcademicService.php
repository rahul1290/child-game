<?php

namespace App\Services;

use App\Models\SchoolClass;
use App\Models\Subject;
use App\Models\Topic;
use App\Repositories\AcademicRepository;

class AcademicService
{
    /** @var AcademicRepository */
    protected $repository;

    /** @var AuditLogService */
    protected $auditLog;

    public function __construct(AcademicRepository $repository, AuditLogService $auditLog)
    {
        $this->repository = $repository;
        $this->auditLog = $auditLog;
    }

    public function listClasses($onlyActive = true)
    {
        return $this->repository->getClasses($onlyActive);
    }

    public function listSubjects($onlyActive = true)
    {
        return $this->repository->getSubjects($onlyActive);
    }

    public function listTopics(array $filters = [], $onlyActive = true)
    {
        return $this->repository->getTopics($filters, $onlyActive);
    }

    public function createClass(array $data, $actorId)
    {
        $schoolClass = SchoolClass::create($data);
        $this->auditLog->record($actorId, 'class.created', 'classes', $schoolClass->id, null, $schoolClass->toArray());

        return $schoolClass;
    }

    public function updateClass(SchoolClass $schoolClass, array $data, $actorId)
    {
        $old = $schoolClass->toArray();
        $schoolClass->update($data);
        $this->auditLog->record($actorId, 'class.updated', 'classes', $schoolClass->id, $old, $schoolClass->toArray());

        return $schoolClass;
    }

    public function createSubject(array $data, $actorId)
    {
        $subject = Subject::create($data);
        $this->auditLog->record($actorId, 'subject.created', 'subjects', $subject->id, null, $subject->toArray());

        return $subject;
    }

    public function updateSubject(Subject $subject, array $data, $actorId)
    {
        $old = $subject->toArray();
        $subject->update($data);
        $this->auditLog->record($actorId, 'subject.updated', 'subjects', $subject->id, $old, $subject->toArray());

        return $subject;
    }

    public function createTopic(array $data, $actorId)
    {
        $topic = Topic::create($data);
        $this->auditLog->record($actorId, 'topic.created', 'topics', $topic->id, null, $topic->toArray());

        return $topic->load(['schoolClass', 'subject']);
    }

    public function updateTopic(Topic $topic, array $data, $actorId)
    {
        $old = $topic->toArray();
        $topic->update($data);
        $this->auditLog->record($actorId, 'topic.updated', 'topics', $topic->id, $old, $topic->toArray());

        return $topic->load(['schoolClass', 'subject']);
    }
}
