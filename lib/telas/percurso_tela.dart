import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../app_scope.dart';
import '../modelos/modelos.dart';
import '../ui/visual.dart';
import 'registrar_tela.dart';

/// Tela 2: mapa com cada trecho por status e abas para comparar caminhos.
class PercursoTela extends StatefulWidget {
  const PercursoTela({super.key, required this.destino, required this.evitar});

  final Destino destino;
  final Set<Obstaculo> evitar;

  @override
  State<PercursoTela> createState() => _PercursoTelaState();
}

class _PercursoTelaState extends State<PercursoTela> {
  Future<List<Rota>>? _rotas;
  int _aba = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _rotas ??= _buscar();
  }

  Future<List<Rota>> _buscar() =>
      AppScope.of(context).api.rotas(widget.destino, widget.evitar);

  void _recarregar() => setState(() => _rotas = _buscar());

  Future<void> _abrirTrecho(Trecho trecho) async {
    final registrou = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => RegistrarTela(trecho: trecho),
    ));
    if (registrou == true && mounted) _recarregar();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Rota>>(
      future: _rotas,
      builder: (context, snap) {
        final titulo = Text('Até ${widget.destino.destino}');
        if (snap.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(title: titulo),
            body: const Center(
              child: CircularProgressIndicator(semanticsLabel: 'Carregando caminhos'),
            ),
          );
        }
        if (snap.hasError) {
          return Scaffold(
            appBar: AppBar(title: titulo),
            body: ErroComRetry(mensagem: '${snap.error}', aoTentar: _recarregar),
          );
        }
        final rotas = snap.data!;
        if (rotas.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: titulo),
            body: const Center(child: Text('Nenhum caminho cadastrado para este destino.')),
          );
        }
        return DefaultTabController(
          length: rotas.length,
          initialIndex: _aba.clamp(0, rotas.length - 1),
          child: Scaffold(
            appBar: AppBar(
              title: titulo,
              actions: [
                IconButton(
                  tooltip: 'Atualizar',
                  onPressed: _recarregar,
                  icon: const Icon(Icons.refresh),
                ),
              ],
              bottom: TabBar(
                isScrollable: rotas.length > 2,
                onTap: (i) => _aba = i,
                tabs: [
                  for (final r in rotas)
                    Tab(
                      height: 56,
                      child: Text(
                        '${r.nome}\n${formatarMetros(r.resumo.totalMetros)}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                for (final r in rotas)
                  _RotaView(
                    rota: r,
                    evitar: widget.evitar,
                    aoAbrirTrecho: _abrirTrecho,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RotaView extends StatelessWidget {
  const _RotaView({required this.rota, required this.evitar, required this.aoAbrirTrecho});

  final Rota rota;
  final Set<Obstaculo> evitar;
  final ValueChanged<Trecho> aoAbrirTrecho;

  @override
  Widget build(BuildContext context) {
    final alturaMapa = MediaQuery.sizeOf(context).height * 0.32;
    return Column(
      children: [
        SizedBox(height: alturaMapa, child: MapaRota(rota: rota)),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              _ResumoRota(rota: rota, evitar: evitar),
              for (var i = 0; i < rota.trechos.length; i++)
                _CartaoTrecho(
                  ordem: i + 1,
                  trecho: rota.trechos[i],
                  aoAbrir: () => aoAbrirTrecho(rota.trechos[i]),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Mapa OSM com cada trecho colorido por status. Além da cor, o traço muda
/// (contínuo, tracejado, pontilhado) e cada trecho tem o número da lista.
class MapaRota extends StatelessWidget {
  const MapaRota({super.key, required this.rota});

  final Rota rota;

  static StrokePattern _traco(Status s) => switch (s) {
        Status.acessivel || Status.barreira => const StrokePattern.solid(),
        Status.desatualizado => StrokePattern.dashed(segments: const [14, 8]),
        Status.semInformacao => const StrokePattern.dotted(spacingFactor: 2),
      };

  @override
  Widget build(BuildContext context) {
    final todos = [
      for (final t in rota.trechos)
        for (final c in t.coordenadas) LatLng(c.lat, c.lng),
    ];
    return Semantics(
      label: 'Mapa do caminho ${rota.nome}. Os mesmos trechos estão na lista abaixo.',
      excludeSemantics: true,
      child: FlutterMap(
        options: MapOptions(
          initialCameraFit: CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(todos),
            padding: const EdgeInsets.all(40),
            maxZoom: 18,
          ),
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
          ),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'br.com.smartway.smartway',
          ),
          PolylineLayer(
            polylines: [
              for (final t in rota.trechos)
                Polyline(
                  points: [for (final c in t.coordenadas) LatLng(c.lat, c.lng)],
                  color: StatusVisual.de(t.status).cor,
                  strokeWidth: t.status == Status.barreira ? 8 : 6,
                  borderColor: Colors.white,
                  borderStrokeWidth: 2,
                  pattern: _traco(t.status),
                ),
            ],
          ),
          MarkerLayer(
            markers: [
              for (var i = 0; i < rota.trechos.length; i++)
                Marker(
                  point: _meio(rota.trechos[i]),
                  width: 30,
                  height: 30,
                  child: _NumeroTrecho(i + 1, rota.trechos[i].status),
                ),
            ],
          ),
          const RichAttributionWidget(
            attributions: [TextSourceAttribution('OpenStreetMap contributors')],
          ),
        ],
      ),
    );
  }

  static LatLng _meio(Trecho t) {
    final a = t.coordenadas.first;
    final b = t.coordenadas.last;
    return LatLng((a.lat + b.lat) / 2, (a.lng + b.lng) / 2);
  }
}

class _NumeroTrecho extends StatelessWidget {
  const _NumeroTrecho(this.numero, this.status);

  final int numero;
  final Status status;

  @override
  Widget build(BuildContext context) {
    final cor = StatusVisual.de(status).cor;
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cor,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Text('$numero',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
  }
}

class _ResumoRota extends StatelessWidget {
  const _ResumoRota({required this.rota, required this.evitar});

  final Rota rota;
  final Set<Obstaculo> evitar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final r = rota.resumo;
    final (IconData icone, String veredito) = r.quantos(Status.barreira) > 0
        ? (Icons.block, 'Tem barreira para você neste caminho.')
        : (r.quantos(Status.desatualizado) + r.quantos(Status.semInformacao)) > 0
            ? (Icons.info_outline, 'Nenhuma barreira conhecida, mas há trechos sem informação recente.')
            : (Icons.check_circle_outline, 'Nenhuma barreira conhecida para você.');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              '${rota.nome}: ${formatarMetros(r.totalMetros)}, ${rota.trechos.length} trechos',
              style: tema.textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icone, size: 22),
              const SizedBox(width: 8),
              Expanded(child: Text(veredito, style: tema.textTheme.bodyLarge)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in Status.values)
                if (r.quantos(s) > 0) _ContagemStatus(status: s, quantidade: r.quantos(s)),
            ],
          ),
          if (evitar.isEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Você não marcou nada para evitar, então nenhum trecho aparece como barreira.',
              style: tema.textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}

class _ContagemStatus extends StatelessWidget {
  const _ContagemStatus({required this.status, required this.quantidade});

  final Status status;
  final int quantidade;

  @override
  Widget build(BuildContext context) {
    final v = StatusVisual.de(status);
    return Semantics(
      label: '$quantidade ${quantidade == 1 ? 'trecho' : 'trechos'} ${v.rotulo.toLowerCase()}',
      excludeSemantics: true,
      child: Chip(
        avatar: Icon(v.icone, color: v.cor, size: 18),
        label: Text('$quantidade ${v.rotulo}'),
        side: BorderSide(color: v.cor),
      ),
    );
  }
}

class _CartaoTrecho extends StatelessWidget {
  const _CartaoTrecho({required this.ordem, required this.trecho, required this.aoAbrir});

  final int ordem;
  final Trecho trecho;
  final VoidCallback aoAbrir;

  String _situacao() {
    final o = trecho.ultimaObservacao;
    if (o == null) return 'Ninguém registrou este trecho ainda.';
    final quando = '${formatarData(o.observadoEm)} (${tempoDesde(o.observadoEm)})';
    if (trecho.status == Status.desatualizado) {
      // Desatualizado vem com motivos vazio: mostra a última condição conhecida.
      return 'Última informação em $quando: ${condicaoEmTexto(o).toLowerCase()}.';
    }
    return 'Visto em $quando.';
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final v = StatusVisual.de(trecho.status);
    final motivos = trecho.motivos.map(rotuloObstaculo).join(', ');
    final descricao = trecho.ultimaObservacao?.descricao;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: v.cor, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: MergeSemantics(
        child: InkWell(
          onTap: aoAbrir,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Semantics(
                      label: 'Trecho $ordem',
                      excludeSemantics: true,
                      child: _NumeroTrecho(ordem, trecho.status),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(trecho.nome, style: tema.textTheme.titleMedium),
                    ),
                    Text(formatarMetros(trecho.comprimentoM), style: tema.textTheme.bodyMedium),
                  ],
                ),
                const SizedBox(height: 8),
                SeloStatus(trecho.status),
                if (motivos.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('Motivo: $motivos',
                      style: tema.textTheme.bodyLarge?.copyWith(
                          color: v.cor, fontWeight: FontWeight.w600)),
                ],
                const SizedBox(height: 6),
                Text(_situacao(), style: tema.textTheme.bodyMedium),
                if (descricao != null) ...[
                  const SizedBox(height: 4),
                  Text('"$descricao"', style: tema.textTheme.bodyMedium),
                ],
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: aoAbrir,
                    icon: const Icon(Icons.edit_note),
                    label: const Text('Registrar observação'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
