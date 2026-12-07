// ignore_for_file: avoid_print, camel_case_types

import 'package:gestao_aluguel/config.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gestao_aluguel/imoveis/cadImoveis.dart';
import 'package:http/http.dart'as http ;
import 'dart:convert';


class imoveis extends StatefulWidget{
  final bool? escolhendo;
  final String userid;
  const imoveis({super.key, 
  required this.userid,
  this .escolhendo});
  @override
  State<imoveis> createState(){
    return imoveisState();
  }
}

class imoveisState extends State<imoveis>{
List<dynamic> retorno = [];
Future<void> pesquisar()async{
var requist = await http.post(Uri.parse("$baseUrl/imoveis/imoveis.php"), 
body: {'id': widget.userid, 'pesquisa':pesquisa.text},);
setState(() {
retorno =[];
retorno = jsonDecode(requist.body);
});
print(requist.statusCode);
print(requist.body);
}
Future<void> retornar()async{
var requist = await http.post(Uri.parse("$baseUrl/imoveis/imoveis.php"), 
body: {'id': widget.userid},);
setState(() {
retorno = jsonDecode(requist.body);
});
print(retorno);

}   
TextEditingController pesquisa= TextEditingController();
   @override
  void initState(){
  super.initState();
  retornar();
  }
  @override
  Widget build(BuildContext context) {
   return Scaffold(
      appBar: AppBar(title: Text("imoveis"),),
      
      body:Column(children: [
      Row( children: [Expanded(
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
  // LIST BUILDER AQUI    
        Expanded(child: ListView.builder(
        itemCount: retorno.length,
        itemBuilder:(context, index){   
        return ListTile(
        leading: Icon(Icons.home),  
        title: Text(retorno[index]["descricao"],
        style: Theme.of(context).textTheme.bodyLarge),
      subtitle: Text(retorno[index]["endereco"]!),
        trailing: Text(
    retorno[index]["valorAluguel"] != null ? "R\$"+retorno[index]['valorAluguel'] : "não alugado",
    style: Theme.of(context).textTheme.bodyLarge,
  ),

      onTap:()async{ await Navigator.push(context, MaterialPageRoute(builder: (context) =>ImoveisForms(userid: widget.userid, imovel: retorno[index])));
        retornar();},
        );
  
      }),)
      ],),
    floatingActionButton: FloatingActionButton(child: Icon(Icons.add),
        onPressed: ()async{ await Navigator.push(context, MaterialPageRoute(builder: (context) =>ImoveisForms(userid: widget.userid, imovel: {}, )));
        retornar();}
        ),  
    );  
    
  }
}