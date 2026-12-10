import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/inicio_controller.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/estado_carga.dart';
import '../../core/utils/formatters.dart';
import '../../models/models.dart';
import '../shared/widgets/cabecalho.dart';
import '../shared/widgets/chip_opcao.dart';
import '../shared/widgets/erro_com_retry.dart';
import '../shared/widgets/rodape.dart';
import '../shared/widgets/titulo_secao.dart';
import 'widgets/campo_destino.dart';

/// Tela 1: escolhe o destino, como a pessoa se desloca e o que evitar.
class InicioView extends StatelessWidget {
  const InicioView({super.key});

  Future<void> _verCondicoes(BuildContext context, InicioController c) async {
    await c.confirmarDestino();
    if (!context.mounted) return;
    await Navigator.of(context).pushNamed(
      AppRoutes.percurso,
      arguments: PercursoArgs(destino: c.escolhido!, perfil: c.perfil),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<InicioController>();
    final f = Formatters.of(context);
    final l10n = f.l10n;
    final tema = Theme.of(context);

    return Scaffold(
      body: Column(
        children: [
          Cabecalho(titulo: l10n.inicioTitulo, grande: true, child: const CampoDestino()),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              children: [
                if (c.estado == EstadoCarga.erro)
                  ErroComRetry(erro: c.erro, aoTentar: c.carregar),
                TituloSecao(l10n.inicioMeDesloco),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final d in Deslocamento.values)
                      ChipOpcao(
                        rotulo: f.deslocamento(d),
                        selecionado: c.deslocamento == d,
                        aoMudar: (marcado) => c.escolherDeslocamento(d, marcado),
                        comCheck: false,
                      ),
                  ],
                ),
                TituloSecao(l10n.inicioQueroEvitar),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final o in Obstaculo.values)
                      ChipOpcao(
                        rotulo: f.evitar(o),
                        selecionado: c.evitar.contains(o),
                        aoMudar: (marcado) => c.alternar(o, marcado),
                      ),
                    ChipOpcao(
                      rotulo: l10n.evitarSemInformacao,
                      selecionado: c.evitarSemInformacao,
                      aoMudar: c.alternarSemInformacao,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.inicioSalvo,
                  style: tema.textTheme.bodySmall?.copyWith(color: tema.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Rodape(children: [
            FilledButton(
              onPressed: c.podeContinuar ? () => _verCondicoes(context, c) : null,
              child: Text(l10n.inicioVerCondicoes),
            ),
          ]),
        ],
      ),
    );
  }
}
