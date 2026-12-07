import 'package:gestao_aluguel/config.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

// ignore: camel_case_types
class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() {
    return loginState();
  }
}

// ignore: camel_case_types
class loginState extends State<Login> {
  var mensagemErro = "";
  bool carregando = false;

  TextEditingController nome = TextEditingController();
  TextEditingController dataNascimento = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController senha = TextEditingController();

  final mascaraData = MaskTextInputFormatter(
    mask: "##/##/####",
    filter: {"#": RegExp(r'[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );

  @override
  void dispose() {
    nome.dispose();
    dataNascimento.dispose();
    email.dispose();
    senha.dispose();
    super.dispose();
  }

  // tela: dd/mm/yyyy -> banco: yyyy-mm-dd
  String _paraIso(String br) {
    final p = br.split("/");
    if (p.length != 3) return "";
    return "${p[2]}-${p[1]}-${p[0]}";
  }
Future<void> escolherData() async {
  final hoje = DateTime.now();

  final escolhida = await showDatePicker(
    context: context,
    initialDate: DateTime(hoje.year - 18, hoje.month, hoje.day), // abre em 18 anos atrás
    firstDate: DateTime(1900),
    lastDate: hoje, // não deixa escolher data futura
    helpText: "Data de nascimento",
    cancelText: "Cancelar",
    confirmText: "OK",
    initialEntryMode: DatePickerEntryMode.calendarOnly,
  );

  if (escolhida != null) {
    final d = escolhida.day.toString().padLeft(2, '0');
    final m = escolhida.month.toString().padLeft(2, '0');
    dataNascimento.text = "$d/$m/${escolhida.year}";
  }
}
  Future<void> registrar() async {
    if (nome.text.trim().isEmpty ||
        dataNascimento.text.isEmpty ||
        email.text.trim().isEmpty ||
        senha.text.isEmpty) {
      setState(() => mensagemErro = "preencha todos os campos!");
      return;
    }

    setState(() {
      carregando = true;
      mensagemErro = "";
    });

    try {
      var retorno = await http.post(
        Uri.parse("$baseUrl/cadastro.php"),
        body: {
          'nome': nome.text.trim(),
          'dataNascimento': _paraIso(dataNascimento.text),
          'email': email.text.trim(),
          'senha': senha.text,
        },
      );
      print("Status: ${retorno.statusCode}");
      print("Body: ${retorno.body}");

      if (!mounted) return;

      if (retorno.statusCode == 200) {
        Navigator.pop(context);
      } else {
        final erro = jsonDecode(retorno.body)['erro'] ?? "erro ao cadastrar";
        setState(() => mensagemErro = erro);
      }
    } catch (e) {
      print(e);
      if (mounted) setState(() => mensagemErro = "erro de conexão");
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            spacing: 10,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Image(
                image: AssetImage('assets/images/logo.jpeg'),
                width: 100,
                height: 100,
              ),
              Text(mensagemErro, style: Theme.of(context).textTheme.bodyLarge),
              SizedBox(
                width: 300,
                child: TextField(
                  controller: nome,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: "digite aqui seu nome",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(
   width: 300,
  child: TextField(
    controller: dataNascimento,
    readOnly: true,        // impede digitar, só abre o calendário
    onTap: escolherData,
    decoration: const InputDecoration(
      hintText: "data de nascimento",
      border: OutlineInputBorder(),
      suffixIcon: Icon(Icons.calendar_today),
    ),
  ),
),
              SizedBox(
                width: 300,
                child: TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: "digite aqui seu email",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(
                width: 300,
                child: TextField(
                  controller: senha,
                  obscureText: true,
                  decoration: const InputDecoration(
                    hintText: "digite aqui sua senha",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: carregando ? null : registrar,
                child: Text("registrar"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}