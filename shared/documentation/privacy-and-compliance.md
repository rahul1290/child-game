# Security & Child Privacy Compliance Notes

## Implemented Controls

- **Authentication & RBAC**: Sanctum token authentication, bcrypt password hashing (`Hash::make`), role middleware (`role:admin`, `role:teacher`, `role:student`), and Laravel Policies.
- **No Unnecessary Child PII**: Student profiles are parent-managed (`parent_profiles` -> `student_profiles`) using only display nickname/first name, preferred language, and class level. No email, phone number, surname, or precise geolocation is collected for children.
- **No Social / Chat / Ads**: No public chat, no user-generated public messaging, and no advertising SDKs.
- **Content Safety**: Teachers cannot publish questions directly; all content passes Admin review and approval. Interactive question JSON is validated against strict schemas—arbitrary code/scripts are rejected.
- **Online Answer Key Protection**: Online student endpoints omit `is_correct` and canonical `answer_key` fields; evaluation occurs server-side via `/api/v1/mobile/sessions/{id}/answers`. Offline packs include evaluation metadata strictly for local SQLite gameplay.
- **File Uploads**: Strict MIME type allowlists, max file size enforcement, randomized storage filenames, and non-executable public serving paths.
- **Audit Logging**: Sensitive operations (auth, question submission, approval/rejection, publishing, asset uploads) are recorded in `audit_logs`.

## Pre-Production Regulatory Checklist

- Verify compliance with **Google Play Families Policy** (teacher/parent gate for external links, zero behavioral ad tracking, Families Self-Certified Ads SDK rules if ever monetized).
- Verify compliance with **India Digital Personal Data Protection Act (DPDPA) 2023** Section 9 (verifiable parental consent for children under 18, prohibition on tracking/behavioral monitoring/targeted advertising directed at children).
- Enforce HTTPS-only (`APP_URL=https://...`, HSTS, secure cookies/tokens) in production deployment.
