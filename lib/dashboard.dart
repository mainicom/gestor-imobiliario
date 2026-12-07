// ignore_for_file: camel_case_types, avoid_print
import 'package:gestao_aluguel/config.dart';
import 'package:flutter/material.dart';
import 'package:gestao_aluguel/alugueis/alugueis.dart';
import 'package:gestao_aluguel/imoveis/imoveis.dart';
import 'package:gestao_aluguel/pessoas/pessoas.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';

class dashboard extends StatefulWidget {
  final String userid;

  const dashboard({super.key, required this.userid});

  @override
  State<dashboard> createState() => _dashboardState();
}

class _dashboardState extends State<dashboard> {
  // ---------- cores ----------
  static const _cardCor = Color.fromARGB(255, 18, 18, 75);
  static const _verde = Color(0xFF4CAF50);
  static const _azul = Color(0xFF42A5F5);
  static const _vermelho = Color(0xFFEF5350);
  static const _laranja = Color(0xFFFFA726);

  String nome = "";
  Map<String, dynamic>? dados;
  bool carregando = true;
  String erro = "";

  @override
  void initState() {
    super.initState();
    print(">>> DASHBOARD NOVO ABERTO <<<");
    carregarNome();
    carregarDados();
  }

  // ---------- helpers ----------
  double _n(dynamic v) => double.tryParse(v?.toString() ?? '') ?? 0;
  int _i(dynamic v) => int.tryParse(v?.toString() ?? '') ?? 0;

  // 1234.5 -> "R$ 1.234,50"
  String _moeda(double v) {
    final partes = v.abs().toStringAsFixed(2).split('.');
    final inteiro = partes[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (m) => '.',
    );
    return "${v < 0 ? '-' : ''}R\$ $inteiro,${partes[1]}";
  }

  // "2026-11-10" -> "10/11"
  String _diaMes(String iso) {
    final p = iso.split('-');
    if (p.length != 3) return iso;
    return "${p[2]}/${p[1]}";
  }

  static const _meses = [
    'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho',
    'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro'
  ];
  static const _mesesCurtos = [
    'jan', 'fev', 'mar', 'abr', 'mai', 'jun',
    'jul', 'ago', 'set', 'out', 'nov', 'dez'
  ];

  // ---------- dados ----------
  Future<void> carregarNome() async {
    try {
      var retorno = await http.post(
        Uri.parse("$baseUrl/nome.php"),
        body: {'userid': widget.userid},
      );
      if (!mounted) return;
      setState(() => nome = retorno.body);
    } catch (e) {
      print(e);
    }
  }

  Future<void> carregarDados() async {
    try {
      var r = await http
          .post(
            Uri.parse("$baseUrl/dashboard.php"),
            body: {'userid': widget.userid},
          )
          .timeout(const Duration(seconds: 10));
      print("dashboard.php status: ${r.statusCode}");
      print("dashboard.php body: ${r.body}");
      if (!mounted) return;
      if (r.statusCode != 200) {
        final corpo = r.body.length > 300 ? r.body.substring(0, 300) : r.body;
        setState(() {
          erro = "erro ${r.statusCode} no dashboard.php:\n$corpo";
          carregando = false;
        });
        return;
      }
      setState(() {
        dados = jsonDecode(r.body) as Map<String, dynamic>;
        erro = "";
        carregando = false;
      });
    } catch (e) {
      print("erro dashboard: $e");
      if (!mounted) return;
      setState(() {
        erro = "não foi possível carregar:\n$e\n\nurl: $baseUrl/dashboard.php";
        carregando = false;
      });
    }
  }

  // ---------- widgets reutilizáveis ----------
  Widget _card({required Widget child, Color? borda}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardCor,
        borderRadius: BorderRadius.circular(14),
        border: borda != null ? Border.all(color: borda, width: 1.5) : null,
      ),
      child: child,
    );
  }

  Widget _titulo(String texto) {
    return Text(
      texto,
      style: Theme.of(context)
          .textTheme
          .bodyLarge
          ?.copyWith(fontWeight: FontWeight.bold, fontSize: 18),
    );
  }

  Widget _subtexto(String texto, {Color? cor}) {
    return Text(
      texto,
      style: TextStyle(color: cor ?? Colors.white60, fontSize: 13),
    );
  }

  Widget _kpi(IconData icone, String valor, String rotulo, Color cor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardCor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: cor.withValues(alpha: 0.2),
            child: Icon(icone, color: cor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  valor,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                _subtexto(rotulo),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legenda(Color cor, String texto) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: cor, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        _subtexto(texto),
      ],
    );
  }

  // ---------- seções ----------
  Widget _kpis(Map<String, dynamic> d) {
    final total = _i(d['totalImoveis']);
    final alugados = _i(d['alugados']);
    final ocupacao = total == 0 ? 0 : (alugados / total * 100).round();

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.7,
      children: [
        _kpi(Icons.home, "$total", "imóveis", _azul),
        _kpi(Icons.pie_chart, "$ocupacao%", "ocupação", _verde),
        _kpi(Icons.description, "${_i(d['totalAlugueis'])}", "aluguéis ativos", _laranja),
        _kpi(Icons.people, "${_i(d['totalPessoas'])}", "pessoas", Colors.purpleAccent),
      ],
    );
  }

  Widget _resumoMes(Map<String, dynamic> d) {
    final m = d['mes'] as Map<String, dynamic>;
    final previsto = _n(m['previsto']);
    final recebido = _n(m['recebido']);
    final pendente = _n(m['pendente']);
    final progresso = previsto == 0 ? 0.0 : (recebido / previsto).clamp(0.0, 1.0);
    final agora = DateTime.now();

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _titulo("Resumo de ${_meses[agora.month - 1]}"),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _valorMes("Previsto", previsto, _azul),
              _valorMes("Recebido", recebido, _verde),
              _valorMes("Pendente", pendente, _laranja),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progresso,
              minHeight: 10,
              backgroundColor: Colors.white12,
              color: _verde,
            ),
          ),
          const SizedBox(height: 6),
          _subtexto(previsto == 0
              ? "nenhum recebimento gerado para este mês"
              : "${(progresso * 100).round()}% do previsto já foi recebido"),
        ],
      ),
    );
  }

  Widget _valorMes(String rotulo, double valor, Color cor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _subtexto(rotulo),
        const SizedBox(height: 2),
        Text(
          _moeda(valor),
          style: TextStyle(color: cor, fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ],
    );
  }

  Widget _atrasados(Map<String, dynamic> d) {
    final lista = (d['atrasados'] as List);
    final qtd = _i(d['qtdAtrasados']);
    if (qtd == 0) {
      return _card(
        borda: _verde,
        child: Row(
          children: [
            const Icon(Icons.check_circle, color: _verde),
            const SizedBox(width: 10),
            Expanded(
              child: Text("Nenhum pagamento em atraso 🎉",
                  style: Theme.of(context).textTheme.bodyLarge),
            ),
          ],
        ),
      );
    }

    return _card(
      borda: _vermelho,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: _vermelho),
              const SizedBox(width: 8),
              Expanded(child: _titulo("$qtd em atraso")),
              Text(
                _moeda(_n(d['totalAtrasado'])),
                style: const TextStyle(
                    color: _vermelho, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...lista.map((a) => _linhaPagamento(a, _vermelho)),
        ],
      ),
    );
  }

  Widget _proximos(Map<String, dynamic> d) {
    final lista = (d['proximos'] as List);
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _titulo("Próximos vencimentos"),
          const SizedBox(height: 8),
          if (lista.isEmpty) _subtexto("nenhum vencimento pendente"),
          ...lista.map((p) => _linhaPagamento(p, _laranja)),
        ],
      ),
    );
  }

  Widget _linhaPagamento(dynamic p, Color cor) {
    final inquilino = "${p['nome'] ?? ''} ${p['sobrenome'] ?? ''}".trim();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: cor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(_diaMes((p['vencimento'] ?? '').toString()),
                style: TextStyle(color: cor, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(inquilino.isEmpty ? "sem inquilino" : inquilino,
                    style: Theme.of(context).textTheme.bodyLarge),
                _subtexto((p['descricao'] ?? '').toString()),
              ],
            ),
          ),
          Text(_moeda(_n(p['valorPrevisto'])),
              style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }

  Widget _graficoHistorico(Map<String, dynamic> d) {
    // monta os últimos 6 meses (mesmo os que não têm registro ficam com 0)
    final mapa = <String, Map<String, dynamic>>{};
    for (final h in (d['historico'] as List)) {
      mapa[h['mes'].toString()] = h as Map<String, dynamic>;
    }
    final agora = DateTime.now();
    final grupos = <BarChartGroupData>[];
    final rotulos = <String>[];
    double maior = 0;

    for (int i = 0; i < 6; i++) {
      final data = DateTime(agora.year, agora.month - (5 - i), 1);
      final chave = "${data.year}-${data.month.toString().padLeft(2, '0')}";
      final h = mapa[chave];
      final previsto = h == null ? 0.0 : _n(h['previsto']);
      final recebido = h == null ? 0.0 : _n(h['recebido']);
      if (previsto > maior) maior = previsto;
      if (recebido > maior) maior = recebido;
      rotulos.add(_mesesCurtos[data.month - 1]);
      grupos.add(
        BarChartGroupData(
          x: i,
          barsSpace: 4,
          barRods: [
            BarChartRodData(toY: previsto, color: _azul, width: 10,
                borderRadius: BorderRadius.circular(3)),
            BarChartRodData(toY: recebido, color: _verde, width: 10,
                borderRadius: BorderRadius.circular(3)),
          ],
        ),
      );
    }

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _titulo("Previsto x Recebido"),
          const SizedBox(height: 4),
          _subtexto("últimos 6 meses"),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                maxY: maior == 0 ? 100 : maior * 1.2,
                barGroups: grupos,
                gridData: FlGridData(
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (v) =>
                      const FlLine(color: Colors.white12, strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) => Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(rotulos[value.toInt()],
                            style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ),
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                        BarTooltipItem(
                      _moeda(rod.toY),
                      const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 20,
            children: [_legenda(_azul, "previsto"), _legenda(_verde, "recebido")],
          ),
        ],
      ),
    );
  }

  Widget _graficoOcupacao(Map<String, dynamic> d) {
    final alugados = _i(d['alugados']);
    final vagos = _i(d['vagos']);
    final total = alugados + vagos;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _titulo("Ocupação dos imóveis"),
          const SizedBox(height: 12),
          if (total == 0)
            _subtexto("nenhum imóvel cadastrado ainda")
          else
            Row(
              children: [
                SizedBox(
                  width: 140,
                  height: 140,
                  child: PieChart(
                    PieChartData(
                      centerSpaceRadius: 36,
                      sectionsSpace: 3,
                      sections: [
                        PieChartSectionData(
                          value: alugados.toDouble(),
                          color: _verde,
                          radius: 30,
                          title: alugados > 0 ? "$alugados" : "",
                          titleStyle: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        PieChartSectionData(
                          value: vagos.toDouble(),
                          color: _laranja,
                          radius: 30,
                          title: vagos > 0 ? "$vagos" : "",
                          titleStyle: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [
                    _legenda(_verde, "alugados ($alugados)"),
                    _legenda(_laranja, "vagos ($vagos)"),
                    const SizedBox(height: 4),
                    _subtexto("contratos somam ${_moeda(_n(d['receitaContratada']))}/mês"),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _corpo() {
    if (carregando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (dados == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Text(erro, style: Theme.of(context).textTheme.bodyLarge),
            ElevatedButton(
              onPressed: () {
                setState(() => carregando = true);
                carregarDados();
              },
              child: const Text("tentar de novo"),
            ),
          ],
        ),
      );
    }

    final d = dados!;
    return RefreshIndicator(
      onRefresh: carregarDados,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          _kpis(d),
          const SizedBox(height: 16),
          _resumoMes(d),
          const SizedBox(height: 16),
          _atrasados(d),
          const SizedBox(height: 16),
          _graficoHistorico(d),
          const SizedBox(height: 16),
          _graficoOcupacao(d),
          const SizedBox(height: 16),
          _proximos(d),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // recarrega os números sempre que volta de outra tela
    Future<void> abrir(Widget tela) async {
      Navigator.pop(context); // fecha o drawer
      await Navigator.push(context, MaterialPageRoute(builder: (context) => tela));
      carregarDados();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(nome),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => carregando = true);
              carregarDados();
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('imoveis'),
              onTap: () => abrir(imoveis(userid: widget.userid)),
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('pessoas'),
              onTap: () => abrir(Pessoas(
                userid: widget.userid,
                escolhendo: false,
                imovelId: "",
              )),
            ),
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text('alugueis'),
              onTap: () => abrir(alugueis(userid: widget.userid)),
            ),
          ],
        ),
      ),
      body: _corpo(),
    );
  }
}