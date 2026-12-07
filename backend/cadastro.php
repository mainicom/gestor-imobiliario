<?php
$nome           = trim($_POST['nome'] ?? '');
$email          = trim($_POST['email'] ?? '');
$senha          = $_POST['senha'] ?? '';
$dataNascimento = trim($_POST['dataNascimento'] ?? '');

$mysqli = new mysqli("localhost", "root", "", "henrique");
if ($mysqli->connect_error) {
    die(json_encode(['ok' => false, 'erro' => 'erro de conexão']));
}

// me sinto profissional usando hash hehe
$hash = password_hash($senha, PASSWORD_DEFAULT);

$stmt = $mysqli->prepare(
    "INSERT INTO users (nome, dataNascimento, email, senha) VALUES (?, ?, ?, ?)"
);
$stmt->bind_param("ssss", $nome, $dataNascimento, $email, $hash);

if ($stmt->execute()) {
    echo json_encode(['ok' => true]);
} else {
    // 1062 = e-mail duplicado
    http_response_code($mysqli->errno === 1062 ? 409 : 500);
    echo json_encode([
        'ok' => false,
        'erro' => $mysqli->errno === 1062 ? 'email já cadastrado' : 'erro ao cadastrar',
    ]);
}

$stmt->close();
$mysqli->close();
?>
