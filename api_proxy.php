<?php
/**
 * Subfolder front-controller bridge for Apache / cPanel deployments
 * (e.g. https://yourdomain.com/child-game/api/v1/...).
 * Normalizes SCRIPT_NAME so Laravel strips the subfolder prefix cleanly.
 */
if (isset($_SERVER['SCRIPT_NAME'])) {
    $_SERVER['SCRIPT_NAME'] = preg_replace('#/api_proxy\.php$#', '/index.php', $_SERVER['SCRIPT_NAME']);
}
if (isset($_SERVER['PHP_SELF'])) {
    $_SERVER['PHP_SELF'] = preg_replace('#/api_proxy\.php$#', '/index.php', $_SERVER['PHP_SELF']);
}

require __DIR__ . '/backend/public/index.php';
