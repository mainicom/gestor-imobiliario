<?php
$userid = $_POST['userid'];
$aluguelId = $_POST['aluguelId'];
$mysqli = new mysqli("localhost","root", "", "henrique");
if($mysqli->connect_error){
    die("erro de conexão");}

    $sql="SELECT * from recebimentos where idUser ='$userid' and aluguelId = '$aluguelId'";
    $resunt= $mysqli->query($sql);
    $recebimentos=[];
    while($row= $resunt-> fetch_assoc()){
        $recebimentos[]= $row;
    }
    header('Content-Type: application/json');
    echo json_encode($recebimentos);
?>
