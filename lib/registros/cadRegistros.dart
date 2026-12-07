// ignore_for_file: avoid_print, camel_case_types

import 'package:gestao_aluguel/config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class recebimentoForm extends StatefulWidget {
  final String userid;
  final Map recebimento;

  const recebimentoForm({
    super.key,
    required this.userid,
    required this.recebimento,
  });

  @override
  State<recebimentoForm> createState() => _RecebimentoFormState();
}

class _RecebimentoFormState extends State<recebimentoForm> {
  final TextEditingController valorPrevisto = TextEditingController();
  final TextEditingController valorRecebido = TextEditingController();
  final TextEditingController dataPagamento = TextEditingController();

  bool pago = false;
  bool salvando = false;

  final mascaraData = MaskTextInputFormatter(
    mask: "##/##/####",
    filter: {"#": RegExp(r'[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );

  @override
  void initState() {
    super.initState();
    final r = widget.recebimento;
    valorPrevisto.text = (r['valorPrevisto'] ?? "").toString();
    valorRecebido.text = (r['valorRecebido'] ?? "").toString();
    dataPagamento.text = _paraBr((r['dataPagamento'] ?? "").toString());
    pago = r['status'].toString() == "1";
  }

  @override
  void dispose() {
    valorPrevisto.dispose();
    valorRecebido.dispose();
    dataPagamento.dispose();
    super.dispose();
  }

  // ---------- conversões de data ----------
  // banco: yyyy-mm-dd  ->  tela: dd/mm/yyyy
  String _paraBr(String iso) {
    if (iso.isEmpty || iso == "null" || iso.startsWith("0000")) return "";
    final p = iso.split("-");
    if (p.length != 3) return "";
    return "${p[2]}/${p[1]}/${p[0]}";
  }

  // tela: dd/mm/yyyy  ->  banco: yyyy-mm-dd
  String _paraIso(String br) {
    final p = br.split("/");
    if (p.length != 3) return "";
    return "${p[2]}-${p[1]}-${p[0]}";
  }

  // banco: 2026-12-01  ->  tela: 12/2026
  String _mesReferencia() {
    final iso = (widget.recebimento['mesReferencia'] ?? "").toString();
    final p = iso.split("-");
    if (p.length < 2) return iso;
    return "${p[1]}/${p[0]}";
  }

  String _hojeBr() {
    final h = DateTime.now();
    return "${h.day.toString().padLeft(2, '0')}/"
        "${h.month.toString().padLeft(2, '0')}/${h.year}";
  }

  void _aoMudarStatus(bool v) {
    setState(() {
      pago = v;
      if (v) {
        if (valorRecebido.text.isEmpty || valorRecebido.text == "0.00") {
          valorRecebido.text = valorPrevisto.text;
        }
        if (dataPagamento.text.isEmpty) {
          dataPagamento.text = _hojeBr();
        }
      }
    });
  }

  Future<void> salvar() async {
    final valor = valorRecebido.text.replaceAll(",", ".").trim();

    if (valor.isEmpty || double.tryParse(valor) == null) {
      _aviso("informe um valor recebido válido");
      return;
    }
    if (pago && dataPagamento.text.length != 10) {
      _aviso("informe a data do pagamento");
      return;
    }
    if (dataPagamento.text.isNotEmpty && dataPagamento.text.length != 10) {
      _aviso("data incompleta");
      return;
    }

    setState(() => salvando = true);
    try {
      final retorno = await http.post(
        Uri.parse("$baseUrl/recebimentos/alterarRecebimentos.php"),
        body: {
          'userId': widget.userid,
          'recebimentoId': widget.recebimento['id'].toString(),
          'valorRecebido': valor,
          'dataPagamento': _paraIso(dataPagamento.text), // "" vira NULL no PHP
          'status': pago ? '1' : '0',
        },
      );
      print(retorno.statusCode);
      print(retorno.body);
      if (!mounted) return;
      Navigator.pop(context, true); // true = avisa a tela anterior para recarregar
    } catch (e) {
      print(e);
      _aviso("erro ao salvar");
    } finally {
      if (mounted) setState(() => salvando = false);
    }
  }

  void _aviso(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("recebimento ${_mesReferencia()}")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            spacing: 15,
            children: [
              TextField(
                controller: TextEditingController(text: _mesReferencia()),
                readOnly: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  label: Text("mês de referência"),
                ),
              ),
              TextField(
                controller: valorPrevisto,
                readOnly: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  label: Text("valor previsto"),
                  prefixText: "R\$ ",
                ),
              ),

              // ----- editáveis -----
              TextField(
                controller: valorRecebido,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  label: Text("valor recebido"),
                  hintText: "valor que foi pago",
                  prefixText: "R\$ ",
                ),
              ),
              TextField(
                controller: dataPagamento,
                keyboardType: TextInputType.number,
                inputFormatters: [mascaraData],
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  label: Text("data do pagamento"),
                  hintText: "dd/mm/aaaa",
                ),
              ),
              SwitchListTile(
                title: Text(pago ? "Pago" : "Pendente"),
                value: pago,
                onChanged: _aoMudarStatus,
              ),

              ElevatedButton(
                onPressed: salvando ? null : salvar,
                child: Text("salvar alterações"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}