<?php
$userid= $_POST['id'];
$pesquisa = $_POST['pesquisa']??null;
$pessoaId = $_POST['pessoaId']??null;
$mysqli = new mysqli("localhost","root", "", "henrique");
if($mysqli->connect_error){
  die("erro de conexão");}
  if($pessoaId != null){$sql = "SELECT * from Pessoas where idUser ='$userid' and id = '$pessoaId'";}
  else if($pesquisa==null){
    $sql="SELECT * from Pessoas where idUser ='$userid'";}
    else{
      $sql= "SELECT * from Pessoas where idUser ='$userid' and nome LIKE '%$pesquisa%' ";
    }
  $resunt= $mysqli->query($sql);
  $pessoa=[];
  while($row= $resunt-> fetch_assoc()){
    $pessoa[]= $row;
  }
  header('Content-Type: application/json');
  echo json_encode($pessoa);


  ?>
