# Upgrade Path: Laravel 7.x / PHP 7.4 → Modern Supported Stack

> **Disclaimer**: Laravel 7.x (EOL March 2021) and PHP 7.4 (EOL November 2022) do not receive security patches. Do not expose this stack directly to production traffic without planning the upgrade path below or compensating network/WAF controls.

## Recommended Incremental Upgrade Steps

1. **Step 1 — PHP 7.4 → PHP 8.0 / 8.1**:
   - Upgrade `laravel/framework` to `^8.83` (supports PHP 7.3–8.1).
   - Update `laravel/sanctum` to `^2.15` and `guzzlehttp/guzzle` to `^7.4`.
   - Update model factories from legacy closure factories to class-based factories.
   - Update `$casts` and route namespace definitions in `RouteServiceProvider`.
2. **Step 2 — Laravel 8 → Laravel 9 (PHP 8.0–8.2)**:
   - Upgrade `flysystem` v1 → v3 (`Storage` adapters).
   - Replace `SwiftMailer` usage with `Symfony Mailer`.
3. **Step 3 — Laravel 9 → Laravel 10 → Laravel 11 (PHP 8.2 / 8.3)**:
   - Adopt typed properties, enums for `QuestionStatus`, `Difficulty`, and `UserRole`, and native `casts()` methods.
   - Replace `fruitcake/laravel-cors` with Laravel's built-in CORS middleware.
4. **Database & API Contract Continuity**:
   - All 42 normalized tables and `/api/v1/*` JSON contracts remain unchanged across framework upgrades.
   - Shared interaction JSON schemas (`schema_version: 1`) decouple Flutter renderers from backend framework internals.
