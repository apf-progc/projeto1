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
        'SELECT u.id_usuario, u.tipo_usuario, u.nome_completo, u.email, u.senha_hash, u.ativo,
                e.id_empresa, e.razao_social, e.nome_fantasia, e.cnpj
         FROM usuarios u
         INNER JOIN empresas e ON e.id_usuario = u.id_usuario
         WHERE u.email = :email AND u.tipo_usuario = :tipo_usuario
         LIMIT 1'
    );

    $consulta->execute([
        ':email' => $email,
        ':tipo_usuario' => 'empresa',
    ]);

    $empresa = $consulta->fetch();

    if (!$empresa || !password_verify($senha, (string) $empresa['senha_hash'])) {
        responderOperacao(false, 'E-mail ou senha inválidos.', 401);
    }

    if ((int) $empresa['ativo'] !== 1) {
        responderOperacao(false, 'Esta conta empresarial está inativa. Entre em contato com o suporte.', 403);
    }

    $atualizaAcesso = $pdo->prepare(
        'UPDATE usuarios SET ultimo_acesso = NOW() WHERE id_usuario = :id_usuario'
    );
    $atualizaAcesso->execute([':id_usuario' => $empresa['id_usuario']]);

    iniciarSessaoSegura();
    session_regenerate_id(true);

    $_SESSION['usuario'] = [
        'id_usuario' => (int) $empresa['id_usuario'],
        'id_empresa' => (int) $empresa['id_empresa'],
        'tipo_usuario' => (string) $empresa['tipo_usuario'],
        'nome_completo' => (string) $empresa['nome_completo'],
        'email' => (string) $empresa['email'],
        'razao_social' => (string) $empresa['razao_social'],
        'nome_fantasia' => $empresa['nome_fantasia'] !== null ? (string) $empresa['nome_fantasia'] : null,
        'cnpj' => (string) $empresa['cnpj'],
    ];

    responderOperacao(
        true,
        'Login realizado com sucesso! Redirecionando para o painel...',
        200,
        'painel-empresa.html',
        ['usuario' => $_SESSION['usuario']]
    );
} catch (Throwable $e) {
    responderOperacao(false, 'Não foi possível realizar o login no momento. Tente novamente.', 500);
}
