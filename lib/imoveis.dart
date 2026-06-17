
import 'package:flutter/material.dart';
import 'package:http/http.dart'as http ;
import 'dart:convert';

Future<void> retornar()async{
var retorno = await http.post(Uri.parse("http://localhost/imoveis.php"));
print(retorno.body);
print(retorno.statusCode);
}

final retorno = [
  {'nome': 'sla',
  'endereco':'rua dos bobos' },
  {"nome": "casa",
  "endereco": 'rua dos espertos'}

];


class imoveis extends StatefulWidget{
  const imoveis({super.key});
  @override
  State<imoveis> createState(){
    return imoveisState();
  }
}

class imoveisState extends State<imoveis>{
   @override
  Widget build(BuildContext context) {
   return Scaffold(
      appBar: AppBar(title: Text("imoveis"),),
      body: ListView.builder(
        itemCount: retorno.length,
        itemBuilder:(context, index){   
        return ListTile(
        leading: Icon(Icons.home),  
        title: Text(retorno[index]["nome"]!,
        style: Theme.of(context).textTheme.bodyLarge),
      subtitle: Text(retorno[index]["endereco"]!),
      onTap:(){},
        );
        
      }),
    );  
    
  }
}