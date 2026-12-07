<?php

if (isset($_POST['userid'])) {
    $userid = $_POST['userid'];

    // Conexão com o banco de dados (com aspas nas strings)
    $mysqli = new mysqli('localhost', 'root', '', 'henrique');

    if ($mysqli->connect_error) {
        die('Erro de conexão: ' . $mysqli->connect_error);
    }

    $stmt = $mysqli->prepare("SELECT nome FROM users WHERE id = ?");
    $stmt->bind_param("i", $userid);
    $stmt->execute();

    $result = $stmt->get_result();
    $nome = '';

    while ($row = $result->fetch_assoc()) {
        $nome = $row['nome'];
    }


    echo htmlspecialchars($nome);

    $stmt->close();
    $mysqli->close();
}
?>
