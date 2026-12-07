<?php
$imovelId = $_POST['imovelId'];
$idUser = $_POST['userId'];
$mysqli = new mysqli("localhost","root", "", "henrique");
if($mysqli->connect_error){
    die("erro de conexão");}
    $sql2 =  "DELETE FROM propietarios WHERE idImoveis = '$imovelId' AND idUser = '$idUser';";
    $sql ="DELETE FROM imoveis WHERE id = '$imovelId' AND idUser = '$idUser' ;";

    $resunt = $mysqli->query($sql);
    $resunt2= $mysqli->query($sql2);
    if($resunt){echo("okay");}else{echo $mysqli->error;}
    ?>
