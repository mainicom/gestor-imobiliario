// na sexta feira de agosto de 2026 
// o desenvolverdor desse aplicativo
// tomou a deçisão tardia de comentar esse codigo caotico 
// afim de preservar o suspiro sanidade que lhe resta

import 'package:gestao_aluguel/config.dart';
import 'package:flutter/material.dart';
import 'package:gestao_aluguel/imoveis/imoveis.dart';
import 'package:gestao_aluguel/pessoas/pessoas.dart';
import 'package:http/http.dart'as http ;



class ImoveisForms extends StatefulWidget{
 final String userid;
 final Map imovel;
 
 const ImoveisForms({super.key, required this.userid, required this.imovel});
 @override
  State<ImoveisForms> createState() {
   return formState();
  }
}
class formState  extends State<ImoveisForms>{
   var botao = "";
   var listaprop= [];
   var visivel = false;
   @override

  void initState(){
  super.initState();
  analizar();
  }
 void analizar(){
  if(widget.imovel.isEmpty){
  botao = "cadastrar";
  }else{    
    visivel=true;
    botao = "salvar alterações";
    endereco.text = widget.imovel['endereco']?? "";
    descricao.text = widget.imovel['descricao']?? "";
    endereco.text = widget.imovel['endereco'] ?? "";
    bairro.text = widget.imovel['bairro'] ?? "";
    cidade.text = widget.imovel['cidade'] ?? "";
    cep.text = widget.imovel['cep'] ?? "";   
  }}
//=====================COMEÇO DAS FUNÇÕES========================


 // função que abre o dialogo para cadastro de propietarios
 //espera uma lista com os eles
 Future<void> cadPropietario() async{var propietario = await showDialog(context: context, 
  builder: (BuildContext context)=> 
    Dialog(
      backgroundColor: Color.fromARGB(255, 3, 3, 49),
      child: SizedBox(
        width: 300,
        height: 300,
        child: Pessoas(userid: widget.userid, escolhendo: true, imovelId: widget.imovel["id"]?? ""), 
      ),));
      listaprop.add(propietario);
      }

// dialogo que dispara uma função que apaga o imovel em questão
 void dialogo(){showDialog(context: context, 
  builder:(BuildContext context)=> 
  Dialog(child:
   Padding(
   padding: const .all(8.0),
                child: Column(
                  mainAxisSize: .min,
                  mainAxisAlignment: .center,
                  children: <Widget>[
                    const Text('tem certeza que deseja apagar os dados desse imovel?'),
                    const SizedBox(height: 15),
                    TextButton(
                      onPressed: () {
                        apagar();
                      },
                      child: const Text('deletar'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text('cancelar'),
                    ),
                  ],
   ),
   ),
  ));} 


// envia a lista contendo os propietarios
Future<void>enviarpropietaro(prop) async{
    print(prop);
    var tamanho = prop.length;
    var cont = 0;
    for( int i = 0 ; i < tamanho; i++){
    int numero =  prop[i]['porcentagem'];
    cont += numero;  
    if(cont>100){

      listaprop = [];

      break;}
      var retorno = await http.post(Uri.parse("$baseUrl/propietarios/cadPropietarios.php"),
   body:{
   'imovelId': prop[i]['imovelId'].toString(),
   'pessoaId': prop[i]['pessoaid'].toString(),
   'userId': widget.userid,
   'porcentagem': prop[i]['porcentagem'].toString()});   
   print(retorno.body);
      }
   
}


// abre a pagina pessoas no modo de alterar propietarios
 void alterarpropietario(){
Navigator.push(context, MaterialPageRoute(builder: (context) => Pessoas(userid: widget.userid,  imovelId: widget.imovel["id"],alterandoPropietario: true,)));

 }
 // é a função que é chamada pelo dialogo e de fato apaga 
Future <void> apagar()async{
  var retorno =await http.post(
   Uri.parse("$baseUrl/imoveis/delImoveis.php"),
   body:{
    'imovelId': widget.imovel["id"],
    'userId': widget.userid
    });  
    print(retorno.body);
Navigator.pop(context);
Navigator.pop(context);
} 

// função chamada para criar o imovel ela analiza se o imovel esta sendo 
// editado ou criado em hambos os casos ela salva os dados no servidor 
// e tambem chama a função que evia a lista com os propietarios
Future<void> cadastrar ()async{
  if(widget.imovel.isEmpty){
   var retorno =await http.post(
   Uri.parse("$baseUrl/imoveis/cadImoveis.php"),
   body:{
    'bairro': bairro.text,
    'cidade': cidade.text,
    'cep': cep.text,
    'userId': widget.userid,
    'descricao': descricao.text, 
    'endereco': endereco.text});  
    print(retorno.statusCode);
    print(retorno.body);
    var tamanho = listaprop.length;
    var novoId = retorno.body;
    for( int i = 0 ; i < tamanho; i++){
    listaprop[i]["imovelId"] = novoId;
    }
  enviarpropietaro(listaprop);
   

    endereco.text = "";
    descricao.text = "";

    Navigator.pop(context);
 }else{  var retorno =await http.post(
   Uri.parse("$baseUrl/imoveis/alterarImoveis.php"),
   body:{
    'imovelId': widget.imovel["id"],
    'userId': widget.userid,
    'descricao': descricao.text, 
    'endereco': endereco.text,
    'bairro': bairro.text,
    'cidade': cidade.text,
    'cep': cep.text,
    });  
    print(retorno.statusCode);
    print(retorno.body);
    enviarpropietaro(listaprop);
    endereco.text = "";
    descricao.text = "";
    bairro.text ="";
    cep.text = "";
    cidade.text= "";
    Navigator.pop(context);}
 
 
 }
// ======================FIM DAS FUNÇÕES============================

//definimos aqui os controlers 
TextEditingController descricao = TextEditingController();
TextEditingController endereco = TextEditingController();
TextEditingController bairro = TextEditingController();
TextEditingController cidade = TextEditingController();
TextEditingController cep = TextEditingController();

// ==============INICIO DA TELA==================
  @override
 Widget build(BuildContext context){
  return Scaffold(
    appBar: AppBar(title: Text(widget.imovel["descricao"]?? "cadastro de imoveis"),),
    body: Padding(
        padding: const EdgeInsets.only(top: 20.0), 
        child: Column(
        spacing: 15,
        children: [
            SizedBox(
         // width: 500,
          child: TextField(
          controller: descricao,
          decoration: InputDecoration(
          hintText:widget.imovel["descricao"]?? "descrição do imovel", 
          border: OutlineInputBorder(),
          label: Text("descrição")
          ),

          ),

          ),  SizedBox(
          //width: 500,  
          child: TextField(
          controller: endereco,
          decoration: InputDecoration(
            hintText: widget.imovel["endereco"] ??"rua e numero", 
          border: OutlineInputBorder()
          ,label: Text("rua e numero") 
          ),
  
          ),
          ),
SizedBox(
  child: TextField(
    controller: bairro,
    decoration: const InputDecoration(
      hintText: "Bairro",
      border: OutlineInputBorder(),
      label: Text("bairro") 
    ),
  ),
),

SizedBox(
  child: TextField(
    controller: cidade,
    decoration: const InputDecoration(
      hintText: "Cidade",
      border: OutlineInputBorder(),
    label: Text("cidade") 
    ),
  ),
),

SizedBox(
  child: TextField(
    controller: cep,
    keyboardType: TextInputType.number,
    decoration: const InputDecoration(
      hintText: "CEP",
      border: OutlineInputBorder(),
      label: Text("CEP") 
    ),
  ),
),
        TextButton(onPressed: () {cadPropietario();}, child: Text("cadastrar propietario")),
        TextButton(onPressed: (){alterarpropietario();}, child: Text("editar propietarios")),

        ElevatedButton(onPressed: (){cadastrar();}, child: Text(botao)),
          Visibility(
          visible: visivel,
          child: 
          ElevatedButton(onPressed: (){dialogo();} , child: Text("deletar imovel")),
          )]

    )
    )
    );
// ============FIM DA TELA===========    
    }

}