<?php
$idUser     = $_POST['userId']     ?? null;
$porcentagem = $_POST['porcentagem'] ?? null;
$imovelId   = $_POST['imovelId']   ?? null;
$pessoaId   = $_POST['pessoaId']   ?? null;

mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);

try {
    $mysqli = new mysqli("localhost", "root", "", "henrique");

    $stmt = $mysqli->prepare(
        "INSERT INTO propietarios (idImoveis, idPessoas, porcentagem, idUser)
    VALUES (?, ?, ?, ?)"
    );
    $stmt->bind_param("iidi", $imovelId, $pessoaId, $porcentagem, $idUser);
    $stmt->execute();

    echo "Inserido com sucesso! ID: " . $stmt->insert_id;
} catch (mysqli_sql_exception $e) {
    echo "Erro: " . $e->getMessage();
}
