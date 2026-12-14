<?php
declare(strict_types=1);

require_once __DIR__ . '/../config/conexao.php';
require_once __DIR__ . '/../config/auth.php';

if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    responderOperacao(false, 'Método não permitido.', 405);
}

$email = strtolower(trim((string) ($_POST['email'] ?? '')));
$senha = (string) ($_POST['senha'] ?? '');

if (!validarEmailServidor($email)) {
    responderOperacao(false, 'Informe um e-mail válido.', 422);
}

if (!validarSenhaServidor($senha)) {
    responderOperacao(false, 'A senha deve possuir entre 12 e 128 caracteres.', 422);
}

try {
    $pdo = obterConexao();

    $consulta = $pdo->prepare(
        'SELECT id_usuario, tipo_usuario, nome_completo, email, senha_hash, ativo
         FROM usuarios
         WHERE email = :email AND tipo_usuario = :tipo_usuario
         LIMIT 1'
    );

    $consulta->execute([
        ':email' => $email,
        ':tipo_usuario' => 'candidato',
    ]);

    $usuario = $consulta->fetch();

    if (!$usuario || !password_verify($senha, (string) $usuario['senha_hash'])) {
        responderOperacao(false, 'E-mail ou senha inválidos.', 401);
    }

    if ((int) $usuario['ativo'] !== 1) {
        responderOperacao(false, 'Esta conta está inativa. Entre em contato com o suporte.', 403);
    }

    $atualizaAcesso = $pdo->prepare(
        'UPDATE usuarios SET ultimo_acesso = NOW() WHERE id_usuario = :id_usuario'
    );
    $atualizaAcesso->execute([':id_usuario' => $usuario['id_usuario']]);

    iniciarSessaoSegura();
    session_regenerate_id(true);

    $_SESSION['usuario'] = [
        'id_usuario' => (int) $usuario['id_usuario'],
        'tipo_usuario' => (string) $usuario['tipo_usuario'],
        'nome_completo' => (string) $usuario['nome_completo'],
        'email' => (string) $usuario['email'],
    ];

    responderOperacao(
        true,
        'Login realizado com sucesso! Redirecionando para o painel...',
        200,
        'painel-candidato.html',
        ['usuario' => $_SESSION['usuario']]
    );
} catch (Throwable $e) {
    responderOperacao(false, 'Não foi possível realizar o login no momento. Tente novamente.', 500);
}
