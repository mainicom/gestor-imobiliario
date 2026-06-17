import 'package:flutter/material.dart';
import 'package:gestao_aluguel/alugueis.dart';
import 'package:gestao_aluguel/imoveis.dart';
import 'package:gestao_aluguel/pessoas.dart';
/*import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';
*/
class dashboard extends StatelessWidget{
const dashboard({super.key});

@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("henrique"),
      
      ),
      drawer: Drawer(child: ListView(
        children:[
        ListTile(
          title: Text('imoveis'),
          onTap: (){
          Navigator.push(context
          , MaterialPageRoute(builder: (context) => imoveis(),));
          },
        ),
         ListTile(
          title: Text('pessoas'),
          onTap: (){
          Navigator.push(context
          , MaterialPageRoute(builder: (context) => pessoas(),));
          },
          ),
           ListTile(
          title: Text('alugueis'),
          onTap: (){
          Navigator.push(context
          , MaterialPageRoute(builder: (context) => alugueis(),));
          },
        )

      ]
      )
    ),


      body: Center(
            child: Container(),
            )
);
  }


}