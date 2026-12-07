<?php
$pessoaId = $_POST['pessoaId'];
$idUser = $_POST['userId'];
$nome = $_POST['nome'];
$sobrenome = $_POST['sobrenome'];
$cpf = $_POST['cpf'];
$dataNascimento = $_POST['dataNascimento'];
$documentoIdentificacao = $_POST['documentoIdentificacao'];

$mysqli = new mysqli("localhost","root", "", "henrique");
if($mysqli->connect_error){
    die("erro de conexão");}
    $sql ="UPDATE Pessoas  SET nome = '$nome',
    sobrenome = '$sobrenome',
    idUser = '$idUser',
    cpf = '$cpf',
    dataNacimento = '$dataNascimento',
    docId = '$documentoIdentificacao'
    where id = '$pessoaId' ;";
    $resunt = $mysqli->query($sql);
    if($resunt){echo("okay");}else{echo $mysqli->error;}
    ?>
