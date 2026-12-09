import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/percurso_controller.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/estado_carga.dart';
import '../../core/utils/formatters.dart';
import '../../models/models.dart';
import '../shared/widgets/carregando.dart';
import '../shared/widgets/erro_com_retry.dart';
import 'widgets/cartao_trecho.dart';
import 'widgets/mapa_rota.dart';
import 'widgets/resumo_rota.dart';

/// Tela 2: mapa com cada trecho por status e abas para comparar caminhos.
class PercursoView extends StatelessWidget {
  const PercursoView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<PercursoController>();
    final f = Formatters.of(context);
    final l10n = f.l10n;
    final titulo = Text(l10n.percursoTitulo(c.destino.destino));

    if (c.estado != EstadoCarga.pronto || c.rotas.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: titulo),
        body: switch (c.estado) {
          EstadoCarga.carregando => Carregando(l10n.percursoCarregando),
          EstadoCarga.erro => ErroComRetry(erro: c.erro, aoTentar: c.carregar),
          EstadoCarga.pronto => Center(child: Text(l10n.percursoNenhumCaminho)),
        },
      );
    }

    return DefaultTabController(
      length: c.rotas.length,
      initialIndex: c.abaAtual.clamp(0, c.rotas.length - 1),
      child: Scaffold(
        appBar: AppBar(
          title: titulo,
          actions: [
            IconButton(
              tooltip: l10n.atualizar,
              onPressed: c.carregar,
              icon: const Icon(Icons.refresh),
            ),
          ],
          bottom: TabBar(
            isScrollable: c.rotas.length > 2,
            onTap: (i) => c.abaAtual = i,
            tabs: [
              for (final r in c.rotas)
                Tab(
                  height: 56,
                  child: Text('${r.nome}\n${f.distancia(r.resumo.totalMetros)}',
                      textAlign: TextAlign.center),
                ),
            ],
          ),
        ),
        body: TabBarView(
          children: [for (final r in c.rotas) _RotaAba(rota: r)],
        ),
      ),
    );
  }
}

class _RotaAba extends StatelessWidget {
  const _RotaAba({required this.rota});

  final Rota rota;

  Future<void> _abrirTrecho(BuildContext context, Trecho trecho) async {
    final c = context.read<PercursoController>();
    final messenger = ScaffoldMessenger.of(context);
    final mensagem = Formatters.of(context).l10n.observacaoRegistrada;
    final registrou = await Navigator.of(context).pushNamed<bool>(
      AppRoutes.registrar,
      arguments: trecho,
    );
    if (registrou == true) {
      messenger.showSnackBar(SnackBar(content: Text(mensagem)));
      await c.carregar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.read<PercursoController>();
    return Column(
      children: [
        SizedBox(height: MediaQuery.sizeOf(context).height * 0.32, child: MapaRota(rota: rota)),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              ResumoRota(rota: rota, perfilVazio: c.evitar.isEmpty),
              for (var i = 0; i < rota.trechos.length; i++)
                CartaoTrecho(
                  ordem: i + 1,
                  trecho: rota.trechos[i],
                  aoAbrir: () => _abrirTrecho(context, rota.trechos[i]),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
