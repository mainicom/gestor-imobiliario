<?php
$userid   = $_POST['id']       ?? null;
$imovelId = $_POST['imovelId'] ?? null;

mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);

header('Content-Type: application/json');

try {
    $mysqli = new mysqli("localhost", "root", "", "henrique");

    $stmt = $mysqli->prepare(
        "SELECT p.*
        FROM Pessoas p
        INNER JOIN propietarios pr ON pr.idPessoas = p.id
        WHERE p.idUser = ? AND pr.idImoveis = ?"
    );
    $stmt->bind_param("ii", $userid, $imovelId);
    $stmt->execute();

    $result = $stmt->get_result();
    $pessoa = $result->fetch_all(MYSQLI_ASSOC);

    echo json_encode($pessoa);
} catch (mysqli_sql_exception $e) {
    http_response_code(500);
    echo json_encode(["erro" => $e->getMessage()]);
}
