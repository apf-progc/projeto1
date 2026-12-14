<?php
declare(strict_types=1);

require_once __DIR__ . '/../config/conexao.php';
require_once __DIR__ . '/../config/auth.php';

if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    responderOperacao(false, 'Método não permitido.', 405);
}

$razaoSocial = trim((string) ($_POST['razao_social'] ?? ''));
$nomeFantasia = trim((string) ($_POST['nome_fantasia'] ?? ''));
$cnpjInformado = trim((string) ($_POST['cnpj'] ?? ''));
$nomeCompleto = trim((string) ($_POST['nome_completo'] ?? ''));
$email = strtolower(trim((string) ($_POST['email'] ?? '')));
$senha = (string) ($_POST['senha'] ?? '');
$confirmarSenha = (string) ($_POST['confirmar_senha'] ?? '');
$aceiteTermos = isset($_POST['aceite_termos']) && $_POST['aceite_termos'] === '1';

if ($razaoSocial === '' || mb_strlen($razaoSocial, 'UTF-8') > 200) {
    responderOperacao(false, 'Informe a razão social da empresa.', 422);
}

if (mb_strlen($nomeFantasia, 'UTF-8') > 150) {
    responderOperacao(false, 'O nome fantasia deve possuir no máximo 150 caracteres.', 422);
}

if (!validarCnpjServidor($cnpjInformado)) {
    responderOperacao(false, 'Informe um CNPJ válido.', 422);
}

if (!validarNomeCompletoServidor($nomeCompleto)) {
    responderOperacao(false, 'Informe o nome completo do responsável.', 422);
}

if (!validarEmailServidor($email)) {
    responderOperacao(false, 'Informe um e-mail corporativo válido.', 422);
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

$cnpjFormatado = formatarCnpjServidor(normalizarCnpj($cnpjInformado));

try {
    $pdo = obterConexao();

    $verificaEmail = $pdo->prepare('SELECT id_usuario FROM usuarios WHERE email = :email LIMIT 1');
    $verificaEmail->execute([':email' => $email]);
    if ($verificaEmail->fetch()) {
        responderOperacao(false, 'Já existe uma conta cadastrada com este e-mail.', 409);
    }

    $verificaCnpj = $pdo->prepare('SELECT id_empresa FROM empresas WHERE cnpj = :cnpj LIMIT 1');
    $verificaCnpj->execute([':cnpj' => $cnpjFormatado]);
    if ($verificaCnpj->fetch()) {
        responderOperacao(false, 'Já existe uma empresa cadastrada com este CNPJ.', 409);
    }

    $pdo->beginTransaction();

    $senhaHash = password_hash($senha, PASSWORD_DEFAULT);

    $inserirUsuario = $pdo->prepare(
        'INSERT INTO usuarios (tipo_usuario, nome_completo, email, senha_hash, aceite_termos, ativo)
         VALUES (:tipo_usuario, :nome_completo, :email, :senha_hash, :aceite_termos, 1)'
    );

    $inserirUsuario->execute([
        ':tipo_usuario' => 'empresa',
        ':nome_completo' => $nomeCompleto,
        ':email' => $email,
        ':senha_hash' => $senhaHash,
        ':aceite_termos' => 1,
    ]);

    $idUsuario = (int) $pdo->lastInsertId();

    $inserirEmpresa = $pdo->prepare(
        'INSERT INTO empresas (id_usuario, razao_social, nome_fantasia, cnpj)
         VALUES (:id_usuario, :razao_social, :nome_fantasia, :cnpj)'
    );

    $inserirEmpresa->execute([
        ':id_usuario' => $idUsuario,
        ':razao_social' => $razaoSocial,
        ':nome_fantasia' => $nomeFantasia !== '' ? $nomeFantasia : null,
        ':cnpj' => $cnpjFormatado,
    ]);

    $idEmpresa = (int) $pdo->lastInsertId();

    $pdo->commit();

    responderOperacao(
        true,
        'Empresa cadastrada com sucesso! Redirecionando para o login...',
        201,
        'login-empresa.html',
        [
            'id_usuario' => $idUsuario,
            'id_empresa' => $idEmpresa,
        ]
    );
} catch (PDOException $e) {
    if (isset($pdo) && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    if ($e->getCode() === '23000') {
        responderOperacao(false, 'E-mail ou CNPJ já cadastrado no sistema.', 409);
    }

    responderOperacao(false, 'Não foi possível concluir o cadastro da empresa no momento. Tente novamente.', 500);
}
