<?php
declare(strict_types=1);

require_once __DIR__ . '/auth.php';

iniciarSessaoSegura();

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');

if (empty($_SESSION['usuario']) || !is_array($_SESSION['usuario'])) {
    http_response_code(401);
    echo json_encode([
        'autenticado' => false,
        'usuario' => null,
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

echo json_encode([
    'autenticado' => true,
    'usuario' => $_SESSION['usuario'],
], JSON_UNESCAPED_UNICODE);
