# Kids Learning & Interactive Gaming Platform

A commercial-grade, bilingual (Hindi & English), offline-first educational gaming platform for students in **Classes 1–8**.

## Monorepo Structure

```text
child-game/
├── backend/                  # Laravel 7.x + PHP 7.4 + MySQL 8 modular monolith REST API
├── admin/                    # Next.js + TypeScript Admin & Teacher Dashboard + Visual Editor
├── mobile/                   # Flutter + Dart + SQLite Student Mobile Application
├── shared/
│   ├── interaction-schemas/  # Versioned JSON schemas for interactive question renderers
│   ├── api-contracts/        # OpenAPI 3.0 API specification
│   └── documentation/        # Architecture, privacy, deployment, and upgrade guides
└── README.md
```

## Technology Stack & Legacy Pinning Notice

- **Backend**: Laravel 7.x (`7.30.x`) targeting **PHP 7.4** + MySQL 8 (compatible with MariaDB 10.4+ for local XAMPP development).
  > **Important Notice**: Laravel 7 and PHP 7.4 are end-of-life, unsupported releases and are NOT security-supported. This stack is pinned intentionally per project constraints; dependencies are isolated in `backend/` and a migration roadmap is documented in [shared/documentation/upgrade-path.md](shared/documentation/upgrade-path.md).
- **Admin & Teacher Dashboard**: Next.js + TypeScript.
- **Student Mobile App**: Flutter + Dart + SQLite (`sqflite`) + Rive / Lottie (`Milo` character).

## Quick Start

1. **Backend**: See `backend/.env.example` and `shared/documentation/deployment.md`.
2. **Admin & Teacher Dashboard**: See `admin/.env.example`.
3. **Mobile App**: See `mobile/` and `shared/documentation/architecture.md`.
