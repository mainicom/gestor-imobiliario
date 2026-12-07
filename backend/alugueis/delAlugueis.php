<?php
$aluguelId = $_POST['aluguelId'];
$idUser = $_POST['userId'];
$mysqli = new mysqli("localhost","root", "", "henrique");
if($mysqli->connect_error){
    die("erro de conexão");}
    $sql ="DELETE FROM alugueis WHERE id = '$aluguelId' AND idUser = '$idUser' ;";
    $resunt = $mysqli->query($sql);
    if($resunt){echo("okay");}else{echo $mysqli->error;}
    ?>
