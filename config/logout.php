<?php
declare(strict_types=1);

require_once __DIR__ . '/auth.php';

iniciarSessaoSegura();

$tipo = $_GET['tipo'] ?? ($_SESSION['usuario']['tipo_usuario'] ?? 'candidato');

$_SESSION = [];

if (ini_get('session.use_cookies')) {
    $params = session_get_cookie_params();
    setcookie(
        session_name(),
        '',
        time() - 42000,
        $params['path'],
        $params['domain'],
        (bool) $params['secure'],
        (bool) $params['httponly']
    );
}

session_destroy();

$destino = $tipo === 'empresa'
    ? '../organizacao/login-empresa.html'
    : '../candidato/login-candidato.html';

header('Location: ' . $destino);
exit;
