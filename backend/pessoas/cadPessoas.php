<?php
$idUser = $_POST['userId'];
$nome = $_POST['nome'];
$sobrenome = $_POST['sobrenome'];
$cpf = $_POST['cpf'];
$dataNascimento = $_POST['dataNascimento'];
$documentoIdentificacao = $_POST['documentoIdentificacao'];

$mysqli = new mysqli("localhost","root", "", "henrique");
if($mysqli->connect_error){
    die("erro de conexão");}
    $sql = "INSERT INTO Pessoas
    (nome, sobrenome, cpf, dataNacimento, docId, idUser)
    VALUES
    ('$nome', '$sobrenome', '$cpf', '$dataNascimento', '$documentoIdentificacao', '$idUser')";

    $resunt = $mysqli->query($sql);
    ?>
