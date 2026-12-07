// ignore_for_file: unused_local_variable

import 'package:gestao_aluguel/config.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart'as http ;
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';


class Pessoasforms extends StatefulWidget{
 final String userid;
 final Map pessoa;
 
 const Pessoasforms({super.key, required this.userid, required this.pessoa});
 @override
  State<Pessoasforms> createState() {
   return formState();
  }
}
class formState  extends State<Pessoasforms>{
   var visivel = false;
   var botao = "";
   @override
  void initState(){
  super.initState();
  analizar();
  }
 void analizar(){
  if(widget.pessoa.isEmpty){
  botao = "cadastrar";
  }else{    botao = "salvar alterações";
            visivel=true;
  }
 sobrenome.text = widget.pessoa["sobrenome"]?? "";
    nome.text = widget.pessoa['nome']?? "";
    cpf.text = widget.pessoa["cpf"] ?? "";
    dataNascimento.text = widget.pessoa["dataNacimento"] ?? "";
    documentoIdentificacao.text =
    widget.pessoa["docId"] ?? "";

 }
 var mascaraCpf = MaskTextInputFormatter(
  mask: "###-###-###/#",
    filter: { "#": RegExp(r'[0-9]') },
    type: MaskAutoCompletionType.lazy,
); 
var mascaraData = MaskTextInputFormatter(
  mask: "##/##/####",
    filter: { "#": RegExp(r'[0-9]') },
    type: MaskAutoCompletionType.lazy,
); 
void dialogo(){showDialog(context: context, 
  builder:(BuildContext context)=> 
  Dialog(child:
   Padding(
   padding: const .all(8.0),
                child: Column(
                  mainAxisSize: .min,
                  mainAxisAlignment: .center,
                  children: <Widget>[
                    const Text('tem certeza que deseja apagar os dados dessa pessoa?'),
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


Future <void> apagar()async{
  var retorno =await http.post(
   Uri.parse("$baseUrl/pessoas/delPessoas.php"),
   body:{
    'pessoaId': widget.pessoa["id"],
    'userId': widget.userid
    });  
 print(retorno.statusCode);
    print(retorno.body);
Navigator.pop(context);
Navigator.pop(context);
setState(() {
  
});
}


Future<void> cadastrar()async{
  if(widget.pessoa.isEmpty){
   var retorno =await http.post(
   Uri.parse("$baseUrl/pessoas/cadPessoas.php"),
   body:{
    'userId': widget.userid,
    'nome': nome.text, 
    'sobrenome': sobrenome.text,
    'cpf': cpf.text,
  'dataNascimento': dataNascimento.text,
  'documentoIdentificacao': documentoIdentificacao.text,
    });  
    sobrenome.text = "";
    nome.text = "";
    Navigator.pop(context);
 }else{  var retorno =await http.post(
   Uri.parse("$baseUrl/pessoas/alterarPessoas.php"),
   body:{
    'pessoaId': widget.pessoa["id"],
    'userId': widget.userid,
    'nome': nome.text, 
    'sobrenome': sobrenome.text,
    'cpf': cpf.text,
    'dataNascimento': dataNascimento.text,
    'documentoIdentificacao': documentoIdentificacao.text,
    });  
    print(retorno.body);
    print(retorno.statusCode);
    nome.text = "";
    sobrenome.text = "";
    Navigator.pop(context);}
 
 
 }
 TextEditingController cpf = TextEditingController();
 TextEditingController dataNascimento = TextEditingController();
 TextEditingController documentoIdentificacao = TextEditingController();
 TextEditingController nome =  TextEditingController();
 TextEditingController sobrenome = TextEditingController();
  @override
 Widget build(BuildContext context){
  return Scaffold(
    appBar: AppBar(title: Text(widget.pessoa["nome"]?? "cadastro de pessoas"),),
    body: Padding(
        padding: const EdgeInsets.only(top: 20.0), 
        child: Column(
        spacing: 15,
       // mainAxisAlignment: MainAxisAlignment.start,
        children: [
            SizedBox(
         // width: 500,
          child: TextField(
          controller: nome,
          decoration: InputDecoration(
          hintText:widget.pessoa["nome"]?? "nome", 
          border: OutlineInputBorder()
          ,label: Text("nome") 
          ),

          ),

          ),  SizedBox(
          //width: 500,  
          child: TextField(
          controller: sobrenome,
          decoration: InputDecoration(
            hintText: widget.pessoa["sobrenome"] ??"sobrenome", 
          border: OutlineInputBorder()
          ,label: Text("sobrenome") 
          ),

          ),
          ),
          SizedBox(
  child: TextField(
    inputFormatters: [mascaraCpf],
    controller: cpf,
    keyboardType: TextInputType.number,
    decoration: InputDecoration(
      hintText: widget.pessoa["cpf"] ?? "CPF",
      border: OutlineInputBorder(),
      label: Text("CPF"),
    ),
  ),
),

SizedBox(
  child: TextField(
    inputFormatters: [mascaraData],
    controller: dataNascimento,
    decoration: InputDecoration(
      hintText: widget.pessoa["dataNascimento"] ?? "Data de nascimento",
      border: OutlineInputBorder(),
      label: Text("Data de nascimento"),
    ),
  ),
),

SizedBox(
  child: TextField(
    controller: documentoIdentificacao,
    decoration: InputDecoration(
      hintText: widget.pessoa["documentoIdentificacao"] ??
          "Documento de identificação",
      border: OutlineInputBorder(),
      label: Text("Documento de identificação"),
    ),
  ),
),

        ElevatedButton(onPressed: (){cadastrar();}, child: Text(botao)),
        Visibility(
          visible: visivel,
          child: 
          ElevatedButton(onPressed: ()=>{dialogo()}, child: Text("deletar pessoa")),
          )
       
        ]
        
    )
    )
    );
    }

}