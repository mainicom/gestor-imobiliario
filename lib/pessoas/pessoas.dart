// na mesma noite em que comentei o codigo cad imoveis tambem eu decidi
// comentar esse arquivo pelos mesmos fins 


// ignore_for_file: avoid_print, camel_case_types

// =========INICIO DOS REQUERIMENTOS============ 
import 'package:gestao_aluguel/config.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gestao_aluguel/pessoas/cadPessoas.dart';
import 'package:http/http.dart'as http ;
import 'dart:convert';

class Pessoas extends StatefulWidget{
  final String userid;
  final bool? escolhendo;
  final String? imovelId;
  final bool? alterandoPropietario;
  
  const Pessoas({super.key, 
  required this.userid,
  this.escolhendo,
  this.imovelId,
  this.alterandoPropietario
  });
// ========== FIM DOS REQUERIMENTOS ============

  @override
  State<Pessoas> createState(){
    return PessoasState();
  }
}


class PessoasState extends State<Pessoas>{
//================INICIO DAS FUNÇÕES===================
List<dynamic> retorno = [];
Future<void> pesquisar()async{
var requist = await http.post(Uri.parse("$baseUrl/pessoas/pessoas.php"), 
body: {'id': widget.userid, 'pesquisa':pesquisa.text},);
setState(() {
retorno =[];
retorno = jsonDecode(requist.body);
});
print(requist.statusCode);
print(requist.body);
}
Future<void> retornar()async{
  if(widget.alterandoPropietario?? false){
    var request = await http.post(Uri.parse("$baseUrl/propietarios/propietarios.php"), 
    body: {'id': widget.userid, 'imovelId':widget.imovelId},);
      setState(() {

        retorno = jsonDecode(request.body);
        appBar= widget.alterandoPropietario ?? false;
        if(widget.escolhendo ?? false){
          visivel = false;
        }
      });
      
  }else{
  var requist = await http.post(Uri.parse("$baseUrl/pessoas/pessoas.php"), 
    body: {'id': widget.userid},);
      setState(() {
        retorno = jsonDecode(requist.body);
        appBar= widget.alterandoPropietario ?? false;
        if(widget.escolhendo ?? false){
          visivel = false;
        }
        });
     
  }

}   



TextEditingController pesquisa= TextEditingController();
   @override
  void initState(){
  super.initState();
  retornar();
  }
  var appBar = false;
  var visivel = true;
 void cadastrarPropietario(pessoaid){
  var propietario = {'pessoaid': pessoaid, 'imovelId': widget.imovelId, 'porcentagem': int.parse(porcentagem.text)};
  Navigator.pop(context, propietario);
}
//  ==============FINAL DAS FUNÇÕES================ 

TextEditingController porcentagem = TextEditingController();
  @override
  Widget build(BuildContext context) {
   return Scaffold(
// ================COMEÇO DA TELA====================      
      appBar: appBar
       ?AppBar(title: Text("propietarios"),)
       :AppBar(title: Text("pessoas"),),
// BODY=======       
      body: Column( children: [  Row( children: [Expanded(
  child: TextField(
    controller: pesquisa,
    decoration: const InputDecoration(
      hintText: "pesquisar",
      border: OutlineInputBorder(),
    ),
  ),),
 ElevatedButton(onPressed: (){pesquisar();},   style: ElevatedButton.styleFrom(
    // 1. Remove o arredondamento padrão das bordas
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.zero, 
    ),
  fixedSize: const Size(10, 50)
  ), child: Icon(CupertinoIcons.search),),

      ]),
       Expanded(child:  ListView.builder(
        itemCount: retorno.length,
        itemBuilder:(context, index){   
        return ListTile(
        leading: Icon(Icons.person),  
        title: Text(retorno[index]["nome"]??"nada aqui",
        style: Theme.of(context).textTheme.bodyLarge),
      subtitle: Text(retorno[index]["sobrenome"]?? "nada aqui ainda"),
      onTap:()async{
        if(widget.escolhendo?? false){var resuntado = await showDialog(context: context,
//    DIALOGO AQUI!!!          
          builder: (BuildContext context)=>
            Dialog(
              backgroundColor: Color.fromARGB(255, 3, 3, 49),
              child: 
              SizedBox( 
                width: 200,
                height: 200,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("porcentagem do imovel que este propietario possue",style: Theme.of(context).textTheme.bodyLarge,),
                       SizedBox(
                      //width: 500,  
                      child: TextField(
                      controller: porcentagem,
                      decoration: InputDecoration(
          border: OutlineInputBorder()
          ),),
          ),
                      ElevatedButton(onPressed: (){cadastrarPropietario(retorno[index]["id"]);}, child: Text("enviar"))],),)
                ,) 
              ); if(resuntado !=null ){
                Navigator.pop(context, resuntado);

              }
              
              }
    else{
       await Navigator.push(context, MaterialPageRoute(builder: (context) =>Pessoasforms(userid: widget.userid, pessoa: retorno[index])));}
        retornar();},
        );
        
      }))
      ,]),
    
    floatingActionButton:Visibility(visible: visivel, child:FloatingActionButton(child: Icon(Icons.person_add),
        onPressed: ()async{ await Navigator.push(context, MaterialPageRoute(builder: (context) => Pessoasforms(userid: widget.userid, pessoa: {}, )));
        retornar();}
        ),)  
      
    );  
    
  }
}
// ================FIM DA TELA====================