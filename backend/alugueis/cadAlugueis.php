<?php
$idUser      = $_POST['userId']      ?? null;
$valor       = $_POST['valor']       ?? null;
$dataInicial = $_POST['dataInicial'] ?? null;
$idImovel    = $_POST['imovelId']    ?? null;
$idPessoa    = $_POST['pessoaId']    ?? null; // inquilino
$diaPagamento = $_POST['diaPagamento'] ?? null;

// Todos os campos são obrigatórios
if ($idUser === null || $valor === null || $dataInicial === null
    || $idImovel === null || $idPessoa === null || $diaPagamento === null) {
    http_response_code(400);
die("campos obrigatorios faltando");
    }

    // Aceita "1200,50" ou "1200.50"
    $valor = (float) str_replace(',', '.', $valor);

    $mysqli = new mysqli("localhost", "root", "", "henrique");
    if ($mysqli->connect_error) {
        die("erro de conexão");
    }

    // Prepared statement: evita SQL injection
    $stmt = $mysqli->prepare(
        "INSERT INTO alugueis (valor, dataInicio, diaPagamento, idUser, imovelId, pessoaId)
    VALUES (?, ?, ?, ?, ?, ?)"
    );
    $stmt->bind_param("dsiiii", $valor, $dataInicial, $diaPagamento, $idUser, $idImovel, $idPessoa);

    if ($stmt->execute()) {
        echo "okay";
    } else {
        echo "erro: " . $stmt->error;
    }

    $stmt->close();
    $mysqli->close();
    ?>
