<?php
// Router static anti-cache untuk server Flutter Web (Port 5000)
// Memastikan browser HP & Laptop selalu memuat build terbaru tanpa tertahan cache lama.
$root = __DIR__ . DIRECTORY_SEPARATOR . 'kost_hanna_app' . DIRECTORY_SEPARATOR . 'build' . DIRECTORY_SEPARATOR . 'web';
$uri  = urldecode(parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?: '/');
$path = realpath($root . DIRECTORY_SEPARATOR . ltrim($uri, '/'));

if ($uri === '/' || !$path || !str_starts_with($path, realpath($root)) || is_dir($path)) {
    $path = $root . DIRECTORY_SEPARATOR . 'index.html';
}

header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
header('Pragma: no-cache');
header('Expires: 0');
header('Access-Control-Allow-Origin: *');

// Jika browser meminta flutter_service_worker.js lama, kirim script self-unregister agar cache lama bersih!
if (basename($path) === 'flutter_service_worker.js') {
    header('Content-Type: application/javascript; charset=utf-8');
    echo "self.addEventListener('install',()=>self.skipWaiting());self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(ks=>Promise.all(ks.map(k=>caches.delete(k)))).then(()=>self.registration.unregister()));});";
    exit;
}

$ext = strtolower(pathinfo($path, PATHINFO_EXTENSION));
$mimeMap = [
    'html' => 'text/html; charset=utf-8',
    'js'   => 'application/javascript; charset=utf-8',
    'mjs'  => 'application/javascript; charset=utf-8',
    'css'  => 'text/css; charset=utf-8',
    'json' => 'application/json; charset=utf-8',
    'png'  => 'image/png',
    'jpg'  => 'image/jpeg',
    'jpeg' => 'image/jpeg',
    'svg'  => 'image/svg+xml',
    'ico'  => 'image/x-icon',
    'wasm' => 'application/wasm',
    'ttf'  => 'font/ttf',
    'otf'  => 'font/otf',
    'woff' => 'font/woff',
    'woff2'=> 'font/woff2',
];
header('Content-Type: ' . ($mimeMap[$ext] ?? (mime_content_type($path) ?: 'application/octet-stream')));
readfile($path);
