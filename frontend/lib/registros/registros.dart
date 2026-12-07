
import 'package:gestao_aluguel/alugueis/alugueis.dart';
import 'package:gestao_aluguel/config.dart';
import 'package:flutter/material.dart';
import 'package:gestao_aluguel/alugueis/cadAlugueis.dart';
import 'package:gestao_aluguel/pessoas/cadPessoas.dart';
import 'package:gestao_aluguel/registros/cadRegistros.dart';
import 'package:http/http.dart'as http ;
import 'dart:convert';
import 'package:flutter/cupertino.dart';

class Registros extends StatefulWidget{
  final String userid;
  final String aluguelId;
  const Registros({super.key, 
  required this.userid,
  required this.aluguelId
  });
  @override
  State<Registros> createState(){
    return registroState();
  }
}

class registroState extends State<Registros>{
List<dynamic> retorno = [];
Future<void> retornar()async{
var requist = await http.post(Uri.parse("$baseUrl/registros/registros.php"),
body: {'userid': widget.userid,  'aluguelId':widget.aluguelId},);
setState(() {
retorno = jsonDecode(requist.body);
print(retorno);
print(requist.statusCode);
});

}   

   @override
  void initState(){
  super.initState();
  retornar();
  }
  @override
  Widget build(BuildContext context) {
   return Scaffold(
      appBar: AppBar(title: Text("registros"),),
      body: ListView.builder(
        itemCount: retorno.length,
        itemBuilder:(context, index){   
        return ListTile(
        leading: Icon(CupertinoIcons.doc_on_clipboard_fill,),  
        title: Text(retorno[index]["mesReferencia"]??"nada aqui",
        style: Theme.of(context).textTheme.bodyLarge),
      subtitle: Text("${retorno[index]["valorPrevisto"] ?? ""} ${retorno[index]["inquilinoSobrenome"] ?? ""} - R\$ ${retorno[index]["valor"] ?? ""}"),
      onTap:()async{ await Navigator.push(context, MaterialPageRoute(builder: (context) => recebimentoForm(userid: widget.userid, recebimento: retorno[index])));
        retornar();},
        );
        
      }), 
    );  


  }
}