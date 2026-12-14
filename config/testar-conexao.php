<?php
declare(strict_types=1);

require_once __DIR__ . '/conexao.php';

header('Content-Type: application/json; charset=utf-8');

try {
    $pdo = obterConexao();
    $versao = $pdo->query('SELECT VERSION()')->fetchColumn();
    $bancoAtual = $pdo->query('SELECT DATABASE()')->fetchColumn();
    $totalTabelas = (int) $pdo->query(
        "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE()"
    )->fetchColumn();

    echo json_encode([
        'sucesso' => true,
        'mensagem' => 'Conexão com o MySQL estabelecida com sucesso.',
        'versao_mysql' => $versao,
        'banco' => $bancoAtual,
        'total_tabelas' => $totalTabelas,
    ], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode([
        'sucesso' => false,
        'mensagem' => 'Falha ao conectar ao banco de dados.',
        'erro' => $e->getMessage(),
    ], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
}
