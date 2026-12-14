<?php
declare(strict_types=1);

require_once __DIR__ . '/../config/conexao.php';
require_once __DIR__ . '/../config/auth.php';

if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    responderOperacao(false, 'Método não permitido.', 405);
}

$nomeCompleto = trim((string) ($_POST['nome_completo'] ?? ''));
$email = strtolower(trim((string) ($_POST['email'] ?? '')));
$senha = (string) ($_POST['senha'] ?? '');
$confirmarSenha = (string) ($_POST['confirmar_senha'] ?? '');
$aceiteTermos = isset($_POST['aceite_termos']) && $_POST['aceite_termos'] === '1';

if (!validarNomeCompletoServidor($nomeCompleto)) {
    responderOperacao(false, 'Informe seu nome completo.', 422);
}

if (!validarEmailServidor($email)) {
    responderOperacao(false, 'Informe um e-mail válido.', 422);
}

if (!validarSenhaServidor($senha)) {
    responderOperacao(false, 'A senha deve possuir entre 12 e 128 caracteres.', 422);
}

if ($senha !== $confirmarSenha) {
    responderOperacao(false, 'As senhas informadas devem ser iguais.', 422);
}

if (!$aceiteTermos) {
    responderOperacao(false, 'É necessário aceitar os Termos de Uso para continuar.', 422);
}

try {
    $pdo = obterConexao();

    $verifica = $pdo->prepare('SELECT id_usuario FROM usuarios WHERE email = :email LIMIT 1');
    $verifica->execute([':email' => $email]);

    if ($verifica->fetch()) {
        responderOperacao(false, 'Já existe uma conta cadastrada com este e-mail.', 409);
    }

    $senhaHash = password_hash($senha, PASSWORD_DEFAULT);

    $inserir = $pdo->prepare(
        'INSERT INTO usuarios (tipo_usuario, nome_completo, email, senha_hash, aceite_termos, ativo)
         VALUES (:tipo_usuario, :nome_completo, :email, :senha_hash, :aceite_termos, 1)'
    );

    $inserir->execute([
        ':tipo_usuario' => 'candidato',
        ':nome_completo' => $nomeCompleto,
        ':email' => $email,
        ':senha_hash' => $senhaHash,
        ':aceite_termos' => 1,
    ]);

    responderOperacao(
        true,
        'Conta criada com sucesso! Redirecionando para o login...',
        201,
        'login-candidato.html',
        ['id_usuario' => (int) $pdo->lastInsertId()]
    );
} catch (PDOException $e) {
    if ($e->getCode() === '23000') {
        responderOperacao(false, 'Já existe uma conta cadastrada com este e-mail.', 409);
    }

    responderOperacao(false, 'Não foi possível concluir o cadastro no momento. Tente novamente.', 500);
}
