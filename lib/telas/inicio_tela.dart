import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../modelos/modelos.dart';
import '../ui/visual.dart';
import 'percurso_tela.dart';

/// Tela 1: escolhe origem/destino e o que evitar.
class InicioTela extends StatefulWidget {
  const InicioTela({super.key});

  @override
  State<InicioTela> createState() => _InicioTelaState();
}

class _InicioTelaState extends State<InicioTela> {
  Future<List<Destino>>? _destinos;
  Destino? _escolhido;
  Set<Obstaculo> _evitar = {};
  bool _iniciado = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_iniciado) {
      _iniciado = true;
      final scope = AppScope.of(context);
      _evitar = scope.perfil.evitar;
      _escolhido = scope.perfil.ultimoDestino;
      _carregar();
    }
  }

  void _carregar() {
    final api = AppScope.of(context).api;
    setState(() {
      _destinos = api.destinos().then((lista) {
        // Mantém o último par usado, se ainda existir; senão, o primeiro.
        if (!lista.contains(_escolhido)) {
          _escolhido = lista.isEmpty ? null : lista.first;
        }
        return lista;
      });
    });
  }

  Future<void> _alternar(Obstaculo o, bool marcado) async {
    setState(() => marcado ? _evitar.add(o) : _evitar.remove(o));
    await AppScope.of(context).perfil.salvarEvitar(_evitar);
  }

  Future<void> _verCaminhos() async {
    final destino = _escolhido;
    if (destino == null) return;
    await AppScope.of(context).perfil.salvarDestino(destino);
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => PercursoTela(destino: destino, evitar: Set.of(_evitar)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Semantics(header: true, child: const Text('SmartWay')),
      ),
      body: FutureBuilder<List<Destino>>(
        future: _destinos,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(semanticsLabel: 'Carregando destinos'),
            );
          }
          if (snap.hasError) {
            return ErroComRetry(mensagem: '${snap.error}', aoTentar: _carregar);
          }
          final destinos = snap.data!;
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  'Veja se o caminho serve para você antes de sair de casa.',
                  style: tema.textTheme.bodyLarge,
                ),
              ),
              _Titulo('Para onde você vai?'),
              if (destinos.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Nenhum caminho cadastrado ainda.'),
                ),
              for (final d in destinos)
                RadioListTile<Destino>(
                  value: d,
                  groupValue: _escolhido,
                  onChanged: (v) => setState(() => _escolhido = v),
                  title: Text(d.destino),
                  subtitle: Text('Saindo de ${d.origem}'),
                  secondary: const Icon(Icons.place_outlined),
                ),
              const SizedBox(height: 8),
              _Titulo('O que você precisa evitar?'),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                child: Text(
                  'Fica salvo só neste celular.',
                  style: tema.textTheme.bodyMedium,
                ),
              ),
              for (final o in Obstaculo.values)
                CheckboxListTile(
                  value: _evitar.contains(o),
                  onChanged: (v) => _alternar(o, v ?? false),
                  title: Text(rotuloObstaculo(o)),
                  subtitle: Text(descricaoObstaculo(o)),
                  secondary: Icon(iconeObstaculo(o)),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  onPressed: _escolhido == null ? null : _verCaminhos,
                  icon: const Icon(Icons.route),
                  label: const Text('Ver caminhos'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Semantics(
          header: true,
          child: Text(texto, style: Theme.of(context).textTheme.titleLarge),
        ),
      );
}
