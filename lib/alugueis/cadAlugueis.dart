// ignore_for_file: avoid_print, camel_case_types

import 'package:gestao_aluguel/config.dart';
import 'dart:convert';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestao_aluguel/registros/registros.dart';
import 'package:http/http.dart' as http;
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
class alugueisforms extends StatefulWidget {
  final String userid;
  final Map aluguel;

  const alugueisforms({super.key, required this.userid, required this.aluguel});
  @override
  State<alugueisforms> createState() => formState();
}

class formState extends State<alugueisforms> {
  var botao = "";
  var visivel = false;

  TextEditingController valor = TextEditingController();
  TextEditingController dataInicial = TextEditingController();
  TextEditingController diaPagamento = TextEditingController();

  // itens selecionados nos dropdowns
  Map<String, dynamic>? inquilino;
  Map<String, dynamic>? imovel;

  @override
  void initState() {
    super.initState();
    analizar();
  }

  void analizar() {
    if (widget.aluguel.isEmpty) {
      botao = "cadastrar";
    } else {
      botao = "salvar alterações";
      visivel = true;
         buscarimovel();
       buscarInquilino();
      
    }
    dataInicial.text = (widget.aluguel["dataInicio"] ?? "").toString();
    valor.text = (widget.aluguel['valor'] ?? "").toString();
    diaPagamento.text = (widget.aluguel['diaPagamento'] ?? "").toString();
  }

  // ---------- buscas usadas pelos dropdowns ----------
Future<void> buscarimovel() async {
  var r = await http.post(Uri.parse("$baseUrl/imoveis/imoveis.php"),
      body: {'id': widget.userid, 'imovelId': widget.aluguel['imovelId'].toString()});
  var lista = jsonDecode(r.body) as List;
  if (lista.isEmpty || !mounted) return;
  setState(() => imovel = lista[0]);
}
var mascaraData = MaskTextInputFormatter(
  mask: "##/##/####",
    filter: { "#": RegExp(r'[0-9]') },
    type: MaskAutoCompletionType.lazy,
); 
Future<void>buscarInquilino()async{
  var r = await http.post(Uri.parse("$baseUrl/pessoas/pessoas.php"),
      body: {'id': widget.userid, 'pessoaId': widget.aluguel['pessoaId'].toString()});
  var lista = jsonDecode(r.body) as List;
  if (lista.isEmpty || !mounted) return;
  setState(() => inquilino = lista[0]);

}
  Future<List<Map<String, dynamic>>> buscarPessoas(String filtro) async {
    var r = await http.post(
      Uri.parse("$baseUrl/pessoas/pessoas.php"),
      body: {'id': widget.userid, 'pesquisa': filtro},
    );
    return (jsonDecode(r.body) as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> buscarImoveis(String filtro) async {
    var r = await http.post(
      Uri.parse("$baseUrl/imoveis/imoveis.php"),
      body: {'id': widget.userid, 'pesquisa': filtro},
    );
    return (jsonDecode(r.body) as List).cast<Map<String, dynamic>>();
  }

  // ---------- ações ----------
  Future<void> apagar() async {
    var retorno = await http.post(
      Uri.parse("$baseUrl/alugueis/delAlugueis.php"),
      body: {
        'aluguelId': widget.aluguel["id"].toString(),
        'userId': widget.userid,
      },
    );
    print(retorno.statusCode);
    print(retorno.body);
    Navigator.pop(context);
    Navigator.pop(context);
  }

  Future<void> cadastrar() async {
    if (inquilino == null || imovel == null || valor.text == "" || dataInicial.text == "" || diaPagamento.text == "") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("preencha todos os campos")),
      );
      return;
    }

    final body = {
      'userId': widget.userid,
      'valor': valor.text,
      'dataInicial': dataInicial.text,
      'diaPagamento': diaPagamento.text,
      'pessoaId': inquilino!['id'].toString(),
      'imovelId': imovel!['id'].toString(),
    };

    if (widget.aluguel.isEmpty) {
      var retorno = await http.post(
        Uri.parse("$baseUrl/alugueis/cadAlugueis.php"),
        body: body,
      );
      print(retorno.body);
    } else {
      body['aluguelId'] = widget.aluguel["id"].toString();
      var retorno = await http.post(
        Uri.parse("$baseUrl/alugueis/alterarAlugueis.php"),
        body: body,
      );
      print(retorno.statusCode);
      print(retorno.body);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("cadastro de aluguel")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            spacing: 15,
            children: [
              // ===== DROPDOWN DE INQUILINO =====
              DropdownSearch<Map<String, dynamic>>(
                items: (filtro, loadProps) => buscarPessoas(filtro),
                selectedItem: inquilino,
                itemAsString: (p) =>
                    "${p['nome'] ?? ''} ${p['sobrenome'] ?? ''}".trim(),
                compareFn: (a, b) => a['id'].toString() == b['id'].toString(),
                 dropdownBuilder: (context, imovel) {
                if (imovel == null) return const Text('Selecione o imóvel');
               return Text(
               "${imovel['nome'] ?? ''} ${imovel['sobrenome'] ?? ''}".trim(),
               style: Theme.of(context).textTheme.bodyLarge
                );
                },
                onSelected: (p) => setState(() => inquilino = p),
                decoratorProps: const DropDownDecoratorProps(
                  baseStyle: TextStyle(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(
                    labelText: "inquilino",
                    border: OutlineInputBorder(),
                  ),
                ),
                popupProps: PopupProps.menu(
                  showSearchBox: true,
                  searchFieldProps: const TextFieldProps(
                    decoration: InputDecoration( 
                      hintText: "pesquisar inquilino",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  emptyBuilder: (context, search) =>
                      const Center(child: Text("nenhuma pessoa encontrada")),
                ),
              ),


              DropdownSearch<Map<String, dynamic>>(
                items: (filtro, loadProps) => buscarImoveis(filtro),
                selectedItem: imovel,
                itemAsString: (i) => (i['descricao'] ?? '').toString(),
                compareFn: (a, b) => a['id'].toString() == b['id'].toString(),
                dropdownBuilder: (context, imovel) {
                if (imovel == null) return const Text('Selecione o imóvel');
               return Text(
                  "${imovel['descricao'] ?? ''} ${imovel['endereco'] ?? ''}".trim(),
               style: Theme.of(context).textTheme.bodyLarge
                );
                },
                onSelected: (i) => setState(() => imovel = i),
                decoratorProps: const DropDownDecoratorProps(
                   baseStyle: TextStyle(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(
                    labelText: "imóvel",
                    border: OutlineInputBorder(),
                  ),
                ),
                popupProps: PopupProps.menu(
                  showSearchBox: true,
                  searchFieldProps: const TextFieldProps(
                    
                    decoration: InputDecoration(
                      hintText: "pesquisar imóvel",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  emptyBuilder: (context, search) =>
                      const Center(child: Text("nenhum imóvel encontrado")),
                ),
              ),

              TextField(
                controller: valor,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  label: Text("valor"),
                  hintText: "valor do aluguel",
                ),
              ),
              TextField(
                inputFormatters: [mascaraData],
                controller: dataInicial,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  label: Text("data do inicio"),
                  hintText: "data do inicio do aluguel",
                ),
              ),
              TextField(
                controller: diaPagamento,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(2),
                ],
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  label: Text("dia do pagamento"),
                  hintText: "dia do pagamento do aluguel",
                ),
              ),
              ElevatedButton(onPressed: cadastrar, child: Text(botao)),
              Visibility(
                visible: visivel,
                child: Column( 
                  spacing: 10,
                  children: [ ElevatedButton(
                  onPressed: apagar,
                  child: const Text("deletar aluguel"),
                ),
                     ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Registros(userid: widget.userid, aluguelId: widget.aluguel['id']),
                          ),
                        );
                      },
                      child: const Text("ver registros"), // Ajustado o texto duplicado aqui
                    ),
                ])
              ),
            ],
          ),
        ),
      ),
    );
  }
}