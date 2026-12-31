<?php
/**
 * Root entry point for subfolder Apache hosting (prevents 403 Forbidden directory listing).
 * If Flutter web build exists at mobile/build/web/index.html, provides direct launch alongside API links.
 */
$basePath = rtrim(str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'] ?? '')), '/');
if ($basePath === '.') {
    $basePath = '';
}
$hasFlutterWeb = file_exists(__DIR__ . '/mobile/build/web/index.html');
$hasVendor = file_exists(__DIR__ . '/backend/vendor/autoload.php');
$hasEnv = file_exists(__DIR__ . '/backend/.env');
?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Kids Learning Adventure — Toddler Edition</title>
  <style>
    body { margin: 0; font-family: system-ui, -apple-system, sans-serif; background: #DCEFFE; color: #0F172A; display: flex; min-height: 100vh; align-items: center; justify-content: center; padding: 24px; }
    .card { background: #FFFFFF; border-radius: 28px; max-width: 560px; width: 100%; padding: 32px; box-shadow: 0 12px 30px rgba(15, 23, 42, 0.08); text-align: center; }
    .badge { display: inline-block; background: #FACC15; color: #0F172A; font-weight: 800; font-size: 13px; padding: 6px 14px; border-radius: 999px; margin-bottom: 14px; }
    h1 { margin: 0 0 8px; font-size: 28px; font-weight: 900; }
    p { color: #475569; font-size: 15px; line-height: 1.5; margin: 0 0 22px; }
    .actions { display: flex; flex-direction: column; gap: 10px; }
    a.btn { display: block; text-decoration: none; font-weight: 800; padding: 14px 18px; border-radius: 18px; transition: opacity .15s; }
    a.btn:hover { opacity: 0.92; }
    .primary { background: #15803D; color: #FFFFFF; }
    .secondary { background: #E0F2FE; color: #0369A1; }
    .status { margin-top: 22px; text-align: left; background: #F8FAFC; border: 1px solid #E2E8F0; border-radius: 16px; padding: 14px 16px; font-size: 13px; }
    .ok { color: #15803D; font-weight: 700; }
    .warn { color: #B45309; font-weight: 700; }
  </style>
</head>
<body>
  <div class="card">
    <div class="badge">Ages 2–5 • English &amp; हिन्दी</div>
    <h1>Kids Learning Adventure</h1>
    <p>Monorepo server is online (<code><?= htmlspecialchars($basePath ?: '/', ENT_QUOTES, 'UTF-8') ?></code>).</p>

    <div class="actions">
      <?php if ($hasFlutterWeb): ?>
        <a class="btn primary" href="<?= htmlspecialchars($basePath, ENT_QUOTES, 'UTF-8') ?>/mobile/build/web/">Open Student Toddler App</a>
      <?php endif; ?>
      <a class="btn secondary" href="<?= htmlspecialchars($basePath, ENT_QUOTES, 'UTF-8') ?>/api/v1/mobile/learning-worlds">Check Learning Worlds API</a>
      <a class="btn secondary" href="<?= htmlspecialchars($basePath, ENT_QUOTES, 'UTF-8') ?>/api/v1/mobile/activities">Check Toddler Activities API</a>
    </div>

    <div class="status">
      <div>Backend dependencies (<code>backend/vendor</code>):
        <span class="<?= $hasVendor ? 'ok' : 'warn' ?>"><?= $hasVendor ? 'Installed' : 'Run composer install in backend/' ?></span>
      </div>
      <div style="margin-top:6px;">Backend config (<code>backend/.env</code>):
        <span class="<?= $hasEnv ? 'ok' : 'warn' ?>"><?= $hasEnv ? 'Configured' : 'Copy backend/.env.example to backend/.env' ?></span>
      </div>
      <div style="margin-top:6px;">Flutter web bundle (<code>mobile/build/web</code>):
        <span class="<?= $hasFlutterWeb ? 'ok' : 'warn' ?>"><?= $hasFlutterWeb ? 'Available' : 'Run flutter build web --base-href=/child-game/mobile/build/web/' ?></span>
      </div>
    </div>
  </div>
</body>
</html>
