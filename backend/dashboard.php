<?php
// dashboard.php  ->  coloque na mesma pasta do nome.php (raiz do servidor)
// Recebe: POST userid
// Devolve: JSON com os números do dashboard

header('Content-Type: application/json; charset=utf-8');

// ====== AJUSTE AQUI: use a mesma conexão que você já usa nos outros .php ======
// Se você já tem um arquivo de conexão (ex: conexao.php), troque este bloco por:
//   include 'conexao.php';   // e garanta que ele cria a variável $pdo
$pdo = new PDO(
    "mysql:host=localhost;dbname=henrique;charset=utf8mb4",
    "root",   // usuário
    "",       // senha
    [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]
);
// ==============================================================================

$userid = $_POST['userid'] ?? '';
if ($userid === '') {
    http_response_code(400);
    echo json_encode(['erro' => 'userid ausente']);
    exit;
}

function um(PDO $pdo, string $sql, array $params) {
    $st = $pdo->prepare($sql);
    $st->execute($params);
    return $st->fetch();
}
function varios(PDO $pdo, string $sql, array $params) {
    $st = $pdo->prepare($sql);
    $st->execute($params);
    return $st->fetchAll();
}

$mesAtual = date('Y-m-01');
$hoje     = date('Y-m-d');
$inicio6  = date('Y-m-01', strtotime('-5 months', strtotime($mesAtual)));

// ---------- contagens ----------
$totalImoveis = um($pdo, "SELECT COUNT(*) c FROM imoveis WHERE idUser = ?", [$userid])['c'];
$alugados     = um($pdo, "SELECT COUNT(DISTINCT imovelId) c FROM alugueis WHERE idUser = ?", [$userid])['c'];
$totalPessoas = um($pdo, "SELECT COUNT(*) c FROM Pessoas WHERE idUser = ?", [$userid])['c'];
$totalAlug    = um($pdo, "SELECT COUNT(*) c FROM alugueis WHERE idUser = ?", [$userid])['c'];
$receitaMensalContratada = um($pdo, "SELECT COALESCE(SUM(valor),0) s FROM alugueis WHERE idUser = ?", [$userid])['s'];

// ---------- mês atual ----------
$mes = um($pdo, "
SELECT COALESCE(SUM(valorPrevisto),0) previsto,
          COALESCE(SUM(valorRecebido),0) recebido,
          COALESCE(SUM(CASE WHEN status = 0 THEN valorPrevisto ELSE 0 END),0) pendente
          FROM recebimentos
          WHERE idUser = ? AND mesReferencia = ?", [$userid, $mesAtual]);

// ---------- histórico dos últimos 6 meses ----------
$historico = varios($pdo, "
SELECT DATE_FORMAT(mesReferencia, '%Y-%m') mes,
                    SUM(valorPrevisto) previsto,
                    SUM(valorRecebido) recebido
                    FROM recebimentos
                    WHERE idUser = ? AND mesReferencia >= ? AND mesReferencia <= ?
                    GROUP BY mes ORDER BY mes", [$userid, $inicio6, $mesAtual]);

// ---------- pendentes (atrasados + próximos vencimentos) ----------
$pendentes = varios($pdo, "
SELECT r.id, r.valorPrevisto,
DATE_ADD(r.mesReferencia,
                    INTERVAL (LEAST(a.diaPagamento, DAY(LAST_DAY(r.mesReferencia))) - 1) DAY) AS vencimento,
                    i.descricao, p.nome, p.sobrenome
                    FROM recebimentos r
                    JOIN alugueis a ON a.id = r.aluguelId
                    JOIN imoveis  i ON i.id = a.imovelId
                    JOIN Pessoas  p ON p.id = a.pessoaId
                    WHERE r.idUser = ? AND r.status = 0
                    ORDER BY vencimento ASC", [$userid]);

$atrasados = [];
$proximos  = [];
$totalAtrasado = 0;
foreach ($pendentes as $p) {
    if ($p['vencimento'] < $hoje) {
        $atrasados[] = $p;
        $totalAtrasado += (float)$p['valorPrevisto'];
    } elseif (count($proximos) < 5) {
        $proximos[] = $p;
    }
}

echo json_encode([
    'totalImoveis'  => (int)$totalImoveis,
                 'alugados'      => (int)$alugados,
                 'vagos'         => max(0, (int)$totalImoveis - (int)$alugados),
                 'totalPessoas'  => (int)$totalPessoas,
                 'totalAlugueis' => (int)$totalAlug,
                 'receitaContratada' => (float)$receitaMensalContratada,
                 'mes'           => $mes,
                 'historico'     => $historico,
                 'atrasados'     => array_slice($atrasados, 0, 10),
                 'qtdAtrasados'  => count($atrasados),
                 'totalAtrasado' => $totalAtrasado,
                 'proximos'      => $proximos,
], JSON_UNESCAPED_UNICODE);
