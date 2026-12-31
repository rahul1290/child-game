# System Architecture — Kids Learning & Interactive Gaming Platform

## Overview

The platform is a modular monolithic system spanning three independently executable applications:

1. **Backend API (`backend/`)**: Laravel 7.x + PHP 7.4 + MySQL 8 (MariaDB 10.4+ compatible).
   - **Authentication**: Laravel Sanctum personal access tokens + `role` middleware (`admin`, `teacher`, `parent`, `student`) + Laravel Policies.
   - **Service Layer**: Business logic lives in `app/Services/` (`AuthService`, `AcademicService`, `QuestionService`, `QuestionEvaluationService`, `InteractionSchemaValidator`, `ApprovalService`, `PublishingService`, `MediaService`, `MobileSyncService`, `AuditLogService`) backed by repositories in `app/Repositories/`.
   - **Database**: 42 normalized relational tables with strict foreign keys, composite indexes, bilingual `*_translations` tables, immutable `question_versions`, and `app_releases` with `release_questions` tombstones.
2. **Admin & Teacher Dashboard (`admin/`)**: Next.js 14 + TypeScript + Tailwind CSS.
   - **Admin Console (`/admin/*`)**: Overview stats, Classes/Subjects/Topics CRUD, Question Bank (search, filter, sort, bulk import), Pending Approvals queue, Teacher Management, Character (`Milo`) animation & message management, Asset Library, Game Management, Release Publishing, Analytics, Settings.
   - **Teacher Studio (`/teacher/*`)**: Role-scoped dashboard, My Questions, Create/Edit Question, Visual Question Editor, Submissions & Admin Feedback tracker.
   - **Visual Question Editor**: 3-panel canvas builder (Component Palette + Media Library | Drag/Move/Resize Canvas + Live Mobile Preview | Properties, Bilingual Content, Answer Config, Milo Settings) with debounced draft autosave and shared `schema_version: 1` compilation.
3. **Student Mobile App (`mobile/`)**: Flutter + Dart + Riverpod + SQLite (`sqflite`) + Lottie/Rive.
   - **Offline-First Storage**: `LocalDatabase` caches catalog, versioned question packs, asset manifest checksums, offline game sessions, subject progress, and earned badges inside atomic SQLite transactions.
   - **Modular Renderers (`lib/renderers/`)**: 10 independent renderers (`mcq`, `true_false`, `fill_blank`, `matching`, `object_counting`, `drag_drop`, `sequence`, `exploration`, `math_blocks`, `character_quiz`) implementing `QuestionRendererContract`.
   - **Milo Character (`lib/character/`)**: `MiloController` drives deterministic reactions (`wave`, `talking`, `thinking`, `happy`, `encouraging`, `celebrating`) in English and Hindi.

## End-to-End MVP Data Flow

```text
Teacher (Next.js Visual Editor)
  └─ POST /api/v1/questions (status: draft)
  └─ POST /api/v1/questions/{id}/submit (status: pending)
       │
       ▼
Admin (Next.js Approvals & Publishing)
  └─ POST /api/v1/questions/{id}/approve (status: approved)
  └─ POST /api/v1/admin/releases/publish (locks QuestionVersion, creates AppRelease)
       │
       ▼
Flutter Student App (Offline-First)
  └─ GET  /api/v1/mobile/sync?since_version=N (downloads delta + tombstones)
  └─ SQLite transaction stores questions & removes tombstones
  └─ POST /api/v1/mobile/sync/acknowledge
  └─ Child plays offline via Renderer -> Milo reacts -> Local SQLite progress saved
  └─ POST /api/v1/mobile/sessions + /answers (syncs progress & rewards to MySQL)
```
