<?php

namespace App\Services;

use App\Models\Character;
use App\Models\InteractionTemplate;
use App\Models\InteractionType;
use App\Models\Question;
use App\Models\QuestionBlank;
use App\Models\QuestionBlankAnswer;
use App\Models\QuestionCharacterSetting;
use App\Models\QuestionInteraction;
use App\Models\QuestionMatch;
use App\Models\QuestionMatchTranslation;
use App\Models\QuestionOption;
use App\Models\QuestionOptionTranslation;
use App\Models\QuestionReview;
use App\Models\QuestionTranslation;
use App\Models\QuestionVersion;
use App\Models\User;
use App\Repositories\QuestionRepository;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class QuestionService
{
    /** @var QuestionRepository */
    protected $repository;

    /** @var InteractionSchemaValidator */
    protected $schemaValidator;

    /** @var AuditLogService */
    protected $auditLog;

    public function __construct(
        QuestionRepository $repository,
        InteractionSchemaValidator $schemaValidator,
        AuditLogService $auditLog
    ) {
        $this->repository = $repository;
        $this->schemaValidator = $schemaValidator;
        $this->auditLog = $auditLog;
    }

    public function listForUser(User $user, array $filters = [])
    {
        return $this->repository->paginateForUser($user, $filters, $filters['per_page'] ?? 15);
    }

    public function create(array $data, User $actor)
    {
        return DB::transaction(function () use ($data, $actor) {
            $isInteractive = $data['question_type'] === Question::TYPE_INTERACTIVE;

            $question = Question::create([
                'uuid' => (string) Str::uuid(),
                'class_id' => (int) $data['class_id'],
                'subject_id' => (int) $data['subject_id'],
                'topic_id' => $data['topic_id'] ?? null,
                'created_by' => $actor->id,
                'question_type' => $data['question_type'],
                'difficulty' => $data['difficulty'] ?? Question::DIFFICULTY_EASY,
                'status' => Question::STATUS_DRAFT,
                'current_version' => 1,
                'canonical_answer' => $this->resolveCanonicalAnswer($data),
                'points' => (int) ($data['points'] ?? 10),
                'estimated_seconds' => (int) ($data['estimated_seconds'] ?? 30),
                'is_interactive' => $isInteractive,
            ]);

            $this->syncTranslations($question, $data['translations']);
            $this->syncTypeSpecificData($question, $data);

            if (!empty($data['interaction'])) {
                $this->upsertPrimaryInteraction($question, $data['interaction']);
            }

            if (!empty($data['character_setting'])) {
                $this->upsertCharacterSetting($question, $data['character_setting']);
            }

            $question = $this->repository->loadFull($question);
            $this->createVersionSnapshot($question, $actor->id, Question::STATUS_DRAFT);

            $this->auditLog->record($actor->id, 'question.created', 'questions', $question->id, null, [
                'question_type' => $question->question_type,
                'class_id' => $question->class_id,
                'subject_id' => $question->subject_id,
            ]);

            return $question;
        });
    }

    public function update(Question $question, array $data, User $actor)
    {
        return DB::transaction(function () use ($question, $data, $actor) {
            $wasPublished = $question->status === Question::STATUS_PUBLISHED;
            $nextVersion = $wasPublished ? ($question->current_version + 1) : $question->current_version;
            $nextStatus = Question::STATUS_DRAFT;

            $oldSummary = [
                'status' => $question->status,
                'current_version' => $question->current_version,
            ];

            $question->update([
                'class_id' => (int) ($data['class_id'] ?? $question->class_id),
                'subject_id' => (int) ($data['subject_id'] ?? $question->subject_id),
                'topic_id' => array_key_exists('topic_id', $data) ? $data['topic_id'] : $question->topic_id,
                'question_type' => $data['question_type'] ?? $question->question_type,
                'difficulty' => $data['difficulty'] ?? $question->difficulty,
                'status' => $nextStatus,
                'current_version' => $nextVersion,
                'canonical_answer' => $this->resolveCanonicalAnswer($data, $question),
                'points' => (int) ($data['points'] ?? $question->points),
                'estimated_seconds' => (int) ($data['estimated_seconds'] ?? $question->estimated_seconds),
                'is_interactive' => ($data['question_type'] ?? $question->question_type) === Question::TYPE_INTERACTIVE,
            ]);

            if (!empty($data['translations'])) {
                $this->syncTranslations($question, $data['translations']);
            }

            $this->syncTypeSpecificData($question, $data, false);

            if (!empty($data['interaction'])) {
                $this->upsertPrimaryInteraction($question, $data['interaction']);
            }

            if (!empty($data['character_setting'])) {
                $this->upsertCharacterSetting($question, $data['character_setting']);
            }

            $question = $this->repository->loadFull($question);

            if ($wasPublished) {
                // Keep existing published_version_id locked and untouched; create new draft version.
                $this->createVersionSnapshot($question, $actor->id, Question::STATUS_DRAFT);
            } else {
                $this->updateOrCreateCurrentVersionSnapshot($question, $actor->id, Question::STATUS_DRAFT);
            }

            $this->auditLog->record($actor->id, 'question.updated', 'questions', $question->id, $oldSummary, [
                'status' => $question->status,
                'current_version' => $question->current_version,
                'spawned_new_version' => $wasPublished,
            ]);

            return $question;
        });
    }

    public function delete(Question $question, User $actor)
    {
        return DB::transaction(function () use ($question, $actor) {
            $old = ['status' => $question->status, 'uuid' => $question->uuid];
            $question->delete();
            $this->auditLog->record($actor->id, 'question.deleted', 'questions', $question->id, $old, null);
        });
    }

    public function submitForApproval(Question $question, User $actor, $comments = null)
    {
        if (!in_array($question->status, [
            Question::STATUS_DRAFT,
            Question::STATUS_REJECTED,
            Question::STATUS_CHANGES_REQUESTED,
        ], true)) {
            throw ValidationException::withMessages([
                'status' => ['Only draft, rejected, or revision-requested questions can be submitted for approval.'],
            ]);
        }

        return DB::transaction(function () use ($question, $actor, $comments) {
            $question->update(['status' => Question::STATUS_PENDING]);
            $question = $this->repository->loadFull($question);

            $version = $this->updateOrCreateCurrentVersionSnapshot($question, $actor->id, Question::STATUS_PENDING);

            QuestionReview::create([
                'question_id' => $question->id,
                'question_version_id' => $version->id,
                'submitted_by' => $actor->id,
                'action' => 'submitted',
                'comments' => $comments,
            ]);

            $this->auditLog->record($actor->id, 'question.submitted', 'questions', $question->id, null, [
                'version_number' => $version->version_number,
            ]);

            return $this->repository->loadFull($question);
        });
    }

    public function upsertPrimaryInteraction(Question $question, array $interactionData)
    {
        $slug = $interactionData['interaction_type'] ?? ($interactionData['config_json']['interaction_type'] ?? null);
        $interactionType = InteractionType::where('slug', $slug)->first();

        if (!$interactionType) {
            throw ValidationException::withMessages([
                'interaction_type' => ['Unknown interaction type: ' . (string) $slug],
            ]);
        }

        $config = $interactionData['config_json'] ?? [];
        $this->schemaValidator->validate($interactionType->slug, $config);

        $templateId = null;
        if (!empty($interactionData['template_slug'])) {
            $template = InteractionTemplate::where('slug', $interactionData['template_slug'])->first();
            $templateId = $template ? $template->id : null;
        } elseif (!empty($interactionData['interaction_template_id'])) {
            $templateId = (int) $interactionData['interaction_template_id'];
        }

        return QuestionInteraction::updateOrCreate(
            ['question_id' => $question->id, 'is_primary' => true],
            [
                'interaction_type_id' => $interactionType->id,
                'interaction_template_id' => $templateId,
                'schema_version' => (int) ($config['schema_version'] ?? 1),
                'renderer_version' => (int) ($config['renderer_version'] ?? $interactionType->min_renderer_version),
                'config_json' => $config,
            ]
        );
    }

    public function upsertCharacterSetting(Question $question, array $settingData)
    {
        $characterId = $settingData['character_id'] ?? null;
        if (!$characterId && !empty($settingData['character_slug'])) {
            $character = Character::where('slug', $settingData['character_slug'])->first();
            $characterId = $character ? $character->id : null;
        }

        if (!$characterId) {
            $defaultChar = Character::where('slug', 'milo')->first();
            $characterId = $defaultChar ? $defaultChar->id : null;
        }

        if (!$characterId) {
            return null;
        }

        return QuestionCharacterSetting::updateOrCreate(
            ['question_id' => $question->id],
            [
                'character_id' => $characterId,
                'intro_state' => $settingData['intro_state'] ?? 'talking',
                'success_state' => $settingData['success_state'] ?? 'celebrating',
                'failure_state' => $settingData['failure_state'] ?? 'encouraging',
                'custom_intro_en' => $settingData['custom_intro_en'] ?? null,
                'custom_intro_hi' => $settingData['custom_intro_hi'] ?? null,
                'show_character' => array_key_exists('show_character', $settingData)
                    ? (bool) $settingData['show_character']
                    : true,
            ]
        );
    }

    public function buildVersionSnapshot(Question $question)
    {
        $question = $this->repository->loadFull($question);

        return [
            'id' => $question->id,
            'uuid' => $question->uuid,
            'class_id' => $question->class_id,
            'subject_id' => $question->subject_id,
            'topic_id' => $question->topic_id,
            'question_type' => $question->question_type,
            'difficulty' => $question->difficulty,
            'points' => $question->points,
            'estimated_seconds' => $question->estimated_seconds,
            'is_interactive' => $question->is_interactive,
            'canonical_answer' => $question->canonical_answer,
            'translations' => $question->translations->mapWithKeys(function ($t) {
                return [
                    $t->language_code => [
                        'question_text' => $t->question_text,
                        'explanation_text' => $t->explanation_text,
                        'hint_text' => $t->hint_text,
                        'audio_media_id' => $t->audio_media_id,
                    ],
                ];
            })->toArray(),
            'options' => $question->options->map(function ($opt) {
                return [
                    'option_key' => $opt->option_key,
                    'sort_order' => $opt->sort_order,
                    'is_correct' => $opt->is_correct,
                    'media_id' => $opt->media_id,
                    'translations' => $opt->translations->mapWithKeys(function ($t) {
                        return [$t->language_code => $t->option_text];
                    })->toArray(),
                ];
            })->values()->toArray(),
            'matches' => $question->matches->map(function ($match) {
                return [
                    'pair_key' => $match->pair_key,
                    'sort_order' => $match->sort_order,
                    'translations' => $match->translations->mapWithKeys(function ($t) {
                        return [
                            $t->language_code => [
                                'left_text' => $t->left_text,
                                'right_text' => $t->right_text,
                            ],
                        ];
                    })->toArray(),
                ];
            })->values()->toArray(),
            'blanks' => $question->blanks->map(function ($blank) {
                return [
                    'blank_key' => $blank->blank_key,
                    'blank_index' => $blank->blank_index,
                    'case_sensitive' => $blank->case_sensitive,
                    'accepted_answers' => $blank->answers->map(function ($ans) {
                        return [
                            'accepted_answer' => $ans->accepted_answer,
                            'is_primary' => $ans->is_primary,
                            'language_code' => $ans->language_code,
                        ];
                    })->values()->toArray(),
                ];
            })->values()->toArray(),
            'interaction' => $question->primaryInteraction ? [
                'interaction_type' => $question->primaryInteraction->interactionType
                    ? $question->primaryInteraction->interactionType->slug
                    : null,
                'schema_version' => $question->primaryInteraction->schema_version,
                'renderer_version' => $question->primaryInteraction->renderer_version,
                'config_json' => $question->primaryInteraction->config_json,
            ] : null,
            'character_setting' => $question->characterSetting ? [
                'character_id' => $question->characterSetting->character_id,
                'character_slug' => $question->characterSetting->character
                    ? $question->characterSetting->character->slug
                    : 'milo',
                'intro_state' => $question->characterSetting->intro_state,
                'success_state' => $question->characterSetting->success_state,
                'failure_state' => $question->characterSetting->failure_state,
                'custom_intro_en' => $question->characterSetting->custom_intro_en,
                'custom_intro_hi' => $question->characterSetting->custom_intro_hi,
                'show_character' => $question->characterSetting->show_character,
            ] : null,
        ];
    }

    public function buildPreviewPayload(Question $question, $language = 'en', $includeAnswers = true)
    {
        $snapshot = $this->buildVersionSnapshot($question);

        if (!$includeAnswers) {
            unset($snapshot['canonical_answer']);
            foreach ($snapshot['options'] as &$opt) {
                unset($opt['is_correct']);
            }
            foreach ($snapshot['blanks'] as &$blank) {
                unset($blank['accepted_answers']);
            }
            if (isset($snapshot['interaction']['config_json']['answer'])) {
                unset($snapshot['interaction']['config_json']['answer']);
            }
        }

        $snapshot['active_language'] = $language;
        $snapshot['version_number'] = $question->current_version;
        $snapshot['status'] = $question->status;

        return $snapshot;
    }

    protected function createVersionSnapshot(Question $question, $actorId, $status)
    {
        return QuestionVersion::create([
            'question_id' => $question->id,
            'version_number' => $question->current_version,
            'status' => $status,
            'snapshot_payload' => $this->buildVersionSnapshot($question),
            'created_by' => $actorId,
            'is_locked' => false,
        ]);
    }

    protected function updateOrCreateCurrentVersionSnapshot(Question $question, $actorId, $status)
    {
        $existing = QuestionVersion::where('question_id', $question->id)
            ->where('version_number', $question->current_version)
            ->first();

        if ($existing && $existing->is_locked) {
            throw ValidationException::withMessages([
                'version' => ['Cannot modify a locked published version.'],
            ]);
        }

        return QuestionVersion::updateOrCreate(
            [
                'question_id' => $question->id,
                'version_number' => $question->current_version,
            ],
            [
                'status' => $status,
                'snapshot_payload' => $this->buildVersionSnapshot($question),
                'created_by' => $existing ? $existing->created_by : $actorId,
            ]
        );
    }

    protected function resolveCanonicalAnswer(array $data, Question $existing = null)
    {
        $type = $data['question_type'] ?? ($existing ? $existing->question_type : null);

        if ($type === Question::TYPE_TRUE_FALSE) {
            if (isset($data['canonical_answer']['correct_value'])) {
                return ['correct_value' => (bool) $data['canonical_answer']['correct_value']];
            }
            if (array_key_exists('correct_boolean', $data)) {
                return ['correct_value' => (bool) $data['correct_boolean']];
            }
            return $existing ? $existing->canonical_answer : ['correct_value' => true];
        }

        return $data['canonical_answer'] ?? ($existing ? $existing->canonical_answer : null);
    }

    protected function syncTranslations(Question $question, array $translations)
    {
        foreach (['en', 'hi'] as $lang) {
            if (!isset($translations[$lang])) {
                continue;
            }
            $item = $translations[$lang];
            QuestionTranslation::updateOrCreate(
                ['question_id' => $question->id, 'language_code' => $lang],
                [
                    'question_text' => $item['question_text'],
                    'explanation_text' => $item['explanation_text'] ?? null,
                    'hint_text' => $item['hint_text'] ?? null,
                    'audio_media_id' => $item['audio_media_id'] ?? null,
                ]
            );
        }
    }

    protected function syncTypeSpecificData(Question $question, array $data, $isCreate = true)
    {
        $type = $question->question_type;

        if ($type === Question::TYPE_MCQ && array_key_exists('options', $data)) {
            $question->options()->delete();
            foreach (array_values($data['options']) as $index => $opt) {
                $option = QuestionOption::create([
                    'question_id' => $question->id,
                    'option_key' => $opt['option_key'] ?? chr(65 + $index),
                    'sort_order' => $opt['sort_order'] ?? ($index + 1),
                    'is_correct' => (bool) ($opt['is_correct'] ?? false),
                    'media_id' => $opt['media_id'] ?? null,
                ]);
                foreach (['en', 'hi'] as $lang) {
                    $text = $opt['translations'][$lang] ?? ($opt['text_' . $lang] ?? null);
                    if ($text !== null) {
                        QuestionOptionTranslation::create([
                            'question_option_id' => $option->id,
                            'language_code' => $lang,
                            'option_text' => $text,
                        ]);
                    }
                }
            }
        }

        if ($type === Question::TYPE_MATCHING && array_key_exists('matches', $data)) {
            $question->matches()->delete();
            foreach (array_values($data['matches']) as $index => $pair) {
                $match = QuestionMatch::create([
                    'question_id' => $question->id,
                    'pair_key' => $pair['pair_key'] ?? ('pair_' . ($index + 1)),
                    'sort_order' => $pair['sort_order'] ?? ($index + 1),
                    'left_media_id' => $pair['left_media_id'] ?? null,
                    'right_media_id' => $pair['right_media_id'] ?? null,
                ]);
                foreach (['en', 'hi'] as $lang) {
                    $left = $pair['translations'][$lang]['left_text'] ?? ($pair['left_text_' . $lang] ?? null);
                    $right = $pair['translations'][$lang]['right_text'] ?? ($pair['right_text_' . $lang] ?? null);
                    if ($left !== null && $right !== null) {
                        QuestionMatchTranslation::create([
                            'question_match_id' => $match->id,
                            'language_code' => $lang,
                            'left_text' => $left,
                            'right_text' => $right,
                        ]);
                    }
                }
            }
        }

        if ($type === Question::TYPE_FILL_BLANK && array_key_exists('blanks', $data)) {
            $question->blanks()->delete();
            foreach (array_values($data['blanks']) as $index => $blankData) {
                $blank = QuestionBlank::create([
                    'question_id' => $question->id,
                    'blank_key' => $blankData['blank_key'] ?? ('blank_' . ($index + 1)),
                    'blank_index' => $blankData['blank_index'] ?? ($index + 1),
                    'case_sensitive' => (bool) ($blankData['case_sensitive'] ?? false),
                ]);
                foreach ($blankData['accepted_answers'] ?? [] as $ansIndex => $ans) {
                    $value = is_array($ans) ? ($ans['accepted_answer'] ?? '') : (string) $ans;
                    if ($value === '') {
                        continue;
                    }
                    QuestionBlankAnswer::create([
                        'question_blank_id' => $blank->id,
                        'accepted_answer' => $value,
                        'is_primary' => is_array($ans) ? (bool) ($ans['is_primary'] ?? ($ansIndex === 0)) : ($ansIndex === 0),
                        'language_code' => is_array($ans) ? ($ans['language_code'] ?? null) : null,
                    ]);
                }
            }
        }
    }
}
