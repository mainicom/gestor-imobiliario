<?php
// while (true){
processo();
// sleep(10);
// }
function processo() {
    $mysqli = new mysqli("localhost", "root", "", "henrique");
    if ($mysqli->connect_error) {
        die("Erro de conexão: " . $mysqli->connect_error);
    }

    $hoje        = new DateTimeImmutable('today');
    $diaHoje     = (int) $hoje->format('j');
    $ultimoDia   = (int) $hoje->format('t');
    $dataHoje    = $hoje->format('Y-m-d');
    $proximoMes  = $hoje->modify('first day of next month')->format('Y-m-d');

    $stmt = $mysqli->prepare(
        "INSERT IGNORE INTO recebimentos
         (aluguelId, mesReferencia, idUser, valorPrevisto, valorRecebido, dataPagamento, status)
         VALUES (?, ?, ?, ?, 0, NULL, 0)"
    );

    $resultado = $mysqli->query("SELECT * FROM alugueis");

    while ($aluguel = $resultado->fetch_assoc()) {
        $diaPagamento = min((int) $aluguel['diaPagamento'], $ultimoDia);

        if ($diaHoje >= $diaPagamento) {
            $id    = (int) $aluguel['id'];
            $user  = (int) $aluguel['idUser'];
            $valor = (float) $aluguel['valor'];

            $stmt->bind_param("isid", $id, $proximoMes, $user, $valor);
            $stmt->execute();
        }
    }

    $stmt->close();
    $mysqli->close();
}
