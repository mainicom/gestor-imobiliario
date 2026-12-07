
<?php
ini_set('display_errors', 1);
error_reporting(E_ALL);
$userid= $_POST['id'];
$pesquisa = $_POST['pesquisa'] ?? null;
$imovelId = $_POST['imovelId'] ?? null;
$mysqli = new mysqli("localhost","root", "", "henrique");
if($mysqli->connect_error){
    die("erro de conexão");}
    if($imovelId != null){
        $sql = "SELECT * FROM imoveis where id = '$imovelId' and idUser = '$userid'";
         }

    else if($pesquisa==null){
        $sql="SELECT imoveis.*, alugueis.valor as valorAluguel
        from imoveis
        LEFT join alugueis on alugueis.imovelId = imoveis.Id
        where imoveis.idUser ='$userid'  ";}
        else{
            $sql="SELECT imoveis.*, alugueis.valor as valorAluguel
            from imoveis
            LEFT join alugueis on alugueis.imovelId = imoveis.Id
            where imoveis.idUser ='$userid' and imoveis.descricao LIKE '%$pesquisa%' ";
        }
        $resunt= $mysqli->query($sql);
        if (!$resunt) {
            die(json_encode(["erro" => $mysqli->error]));
        }
        $imoveis=[];
        while($row= $resunt-> fetch_assoc()){
            $imoveis[]= $row;
        }
        header('Content-Type: application/json');
        echo json_encode($imoveis);


        ?>

