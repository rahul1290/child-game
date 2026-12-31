<?php
/**
 * Subfolder front-controller bridge for Apache / cPanel deployments
 * (e.g. https://yourdomain.com/child-game/api/v1/...).
 * Strips any subfolder prefix before /api or /sanctum and normalizes
 * CGI/mod_rewrite server variables so Laravel 7 routes match reliably.
 */

if (isset($_SERVER['REQUEST_URI'])) {
    if (preg_match('#^(?:.*?)(/(?:api|sanctum)(?:[/?].*)?)$#i', $_SERVER['REQUEST_URI'], $matches)) {
        $_SERVER['REQUEST_URI'] = $matches[1];
    }
}

$_SERVER['SCRIPT_NAME'] = '/index.php';
$_SERVER['PHP_SELF'] = '/index.php';
$_SERVER['SCRIPT_FILENAME'] = __DIR__ . '/backend/public/index.php';

unset(
    $_SERVER['ORIG_SCRIPT_NAME'],
    $_SERVER['PATH_INFO'],
    $_SERVER['ORIG_PATH_INFO']
);

require __DIR__ . '/backend/public/index.php';
