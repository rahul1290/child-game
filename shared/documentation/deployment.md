# Setup & Deployment Guide

## Prerequisites

- **Backend**: PHP 7.4 (or XAMPP PHP 8.0 for local dev while Composer platform is pinned to `7.4.33`), Composer 2.2+, MySQL 8.0+ (or MariaDB 10.4+).
- **Admin & Teacher Dashboard**: Node.js 20+, npm 10+.
- **Mobile App**: Flutter 3.x + Dart SDK 3.x, Android Studio / Android SDK.

---

## 1. Backend Setup (`backend/`)

```powershell
cd backend
copy .env.example .env
# Configure DB_DATABASE, DB_USERNAME, DB_PASSWORD, ADMIN_DEFAULT_EMAIL, ADMIN_DEFAULT_PASSWORD
composer install --no-interaction
php artisan key:generate
php artisan storage:link
php artisan migrate --seed
php artisan serve --host=127.0.0.1 --port=8000
```

Run backend automated tests:
```powershell
php vendor/phpunit/phpunit/phpunit
```

---

## 2. Admin & Teacher Dashboard (`admin/`)

```powershell
cd admin
copy .env.example .env.local
# Ensure NEXT_PUBLIC_API_BASE_URL=http://127.0.0.1:8000/api/v1
npm install
npm run dev
```

Run frontend checks & production build:
```powershell
npm run typecheck
npm test
npm run build
```

---

## 3. Flutter Mobile Application (`mobile/`)

```powershell
cd mobile
flutter pub get
flutter analyze
flutter test
# Run on Android emulator (10.0.2.2 maps to host localhost:8000):
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

Build commercial release Android App Bundle (`.aab`):
```powershell
flutter build appbundle --release --dart-define=API_BASE_URL=https://api.yourdomain.com/api/v1
```

---

## 4. Production Hardening Checklist

- Enforce **HTTPS-only** (`APP_URL=https://...`, TLS 1.2+, HSTS).
- Set `APP_DEBUG=false` and `SEED_DEMO_ACCOUNTS=false`.
- Rotate `APP_KEY` and set strong `ADMIN_DEFAULT_PASSWORD` before initial seeding.
- Configure queue worker (`php artisan queue:work`) and Redis if scaling background jobs.
- Place a WAF / reverse proxy in front of Laravel 7 / PHP 7.4 and schedule the upgrade roadmap in `shared/documentation/upgrade-path.md`.
