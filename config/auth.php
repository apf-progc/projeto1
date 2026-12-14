<?php
declare(strict_types=1);

/**
 * Funções compartilhadas de sessão, validação e resposta HTTP
 * utilizadas nos fluxos de cadastro e autenticação.
 */

function iniciarSessaoSegura(): void
{
    if (session_status() === PHP_SESSION_ACTIVE) {
        return;
    }

    session_set_cookie_params([
        'lifetime' => 0,
        'path' => '/',
        'httponly' => true,
        'samesite' => 'Lax',
    ]);

    session_start();
}

function requisicaoAceitaJson(): bool
{
    $accept = $_SERVER['HTTP_ACCEPT'] ?? '';
    $xhr = $_SERVER['HTTP_X_REQUESTED_WITH'] ?? '';

    return stripos($accept, 'application/json') !== false
        || strcasecmp($xhr, 'XMLHttpRequest') === 0;
}

/**
 * Envia resposta JSON quando a requisição vier via fetch/AJAX,
 * ou redireciona/exibe mensagem simples em envio tradicional de formulário.
 */
function responderOperacao(
    bool $sucesso,
    string $mensagem,
    int $statusHttp = 200,
    ?string $redirecionar = null,
    array $extras = []
): void {
    if (requisicaoAceitaJson()) {
        http_response_code($statusHttp);
        header('Content-Type: application/json; charset=utf-8');

        $payload = array_merge([
            'sucesso' => $sucesso,
            'mensagem' => $mensagem,
        ], $extras);

        if ($redirecionar !== null) {
            $payload['redirecionar'] = $redirecionar;
        }

        echo json_encode($payload, JSON_UNESCAPED_UNICODE);
        exit;
    }

    if ($sucesso && $redirecionar !== null) {
        header('Location: ' . $redirecionar);
        exit;
    }

    http_response_code($statusHttp);
    header('Content-Type: text/html; charset=utf-8');
    $mensagemSegura = htmlspecialchars($mensagem, ENT_QUOTES, 'UTF-8');
    echo "<!doctype html><html lang=\"pt-BR\"><head><meta charset=\"UTF-8\"><title>Ânamo</title></head><body>";
    echo "<p>{$mensagemSegura}</p><p><a href=\"javascript:history.back()\">Voltar</a></p></body></html>";
    exit;
}

function validarNomeCompletoServidor(string $nome): bool
{
    $partes = preg_split('/\s+/u', trim($nome), -1, PREG_SPLIT_NO_EMPTY);
    return is_array($partes) && count($partes) >= 2 && mb_strlen($nome, 'UTF-8') <= 150;
}

function validarEmailServidor(string $email): bool
{
    $email = trim($email);
    return $email !== ''
        && strlen($email) <= 254
        && filter_var($email, FILTER_VALIDATE_EMAIL) !== false;
}

function validarSenhaServidor(string $senha): bool
{
    $tamanho = mb_strlen($senha, 'UTF-8');
    return $tamanho >= 12 && $tamanho <= 128;
}

function calcularDigitoVerificadorServidor(string $base, array $pesos): int
{
    $soma = 0;
    $tamanho = strlen($base);

    for ($i = 0; $i < $tamanho; $i++) {
        $valor = ord($base[$i]) - 48;
        $soma += $valor * $pesos[$i];
    }

    $resto = $soma % 11;
    return $resto < 2 ? 0 : 11 - $resto;
}

function normalizarCnpj(string $cnpj): string
{
    return preg_replace('/[.\s\/-]/', '', strtoupper(trim($cnpj))) ?? '';
}

function formatarCnpjServidor(string $cnpjLimpo): string
{
    return sprintf(
        '%s.%s.%s/%s-%s',
        substr($cnpjLimpo, 0, 2),
        substr($cnpjLimpo, 2, 3),
        substr($cnpjLimpo, 5, 3),
        substr($cnpjLimpo, 8, 4),
        substr($cnpjLimpo, 12, 2)
    );
}

/**
 * Valida CNPJ nos formatos numérico e alfanumérico (mesma regra do script.js).
 */
function validarCnpjServidor(string $cnpj): bool
{
    $limpo = normalizarCnpj($cnpj);

    if (!preg_match('/^[A-Z0-9]{12}[0-9]{2}$/', $limpo)) {
        return false;
    }

    if (preg_match('/^(\d)\1{13}$/', $limpo)) {
        return false;
    }

    $base = substr($limpo, 0, 12);
    $pesos1 = [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
    $pesos2 = [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];

    $d1 = calcularDigitoVerificadorServidor($base, $pesos1);
    $d2 = calcularDigitoVerificadorServidor($base . $d1, $pesos2);

    return $limpo === $base . $d1 . $d2;
}
