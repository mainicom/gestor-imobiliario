<?php
$aluguelId = $_POST['aluguelId'];
$idUser = $_POST['userId'];
$valor = $_POST['valor'];
$imovelId = $_POST['imovelId'];
$pessoaId = $_POST['pessoaId'];
$datainicial = $_POST['dataInicial'];
$diaPagamento = $_POST['diaPagamento'];
$mysqli = new mysqli("localhost","root", "", "henrique");
if($mysqli->connect_error){
    die("erro de conexão");}
    $sql ="UPDATE alugueis  SET valor = '$valor',
dataInicio = '$datainicial',
diaPagamento = '$diaPagamento',
idUser = '$idUser',
pessoaId = '$pessoaId',
imovelId = '$imovelId'
where id = '$aluguelId'
;";
$resunt = $mysqli->query($sql);
if(!$resunt){echo($datainicial );}
?>
