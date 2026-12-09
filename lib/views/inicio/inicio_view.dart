import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/inicio_controller.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/estado_carga.dart';
import '../../core/utils/formatters.dart';
import '../../models/models.dart';
import '../shared/status_visual.dart';
import '../shared/widgets/carregando.dart';
import '../shared/widgets/erro_com_retry.dart';
import '../shared/widgets/titulo_secao.dart';

/// Tela 1: escolhe origem/destino e o que evitar.
class InicioView extends StatelessWidget {
  const InicioView({super.key});

  Future<void> _verCaminhos(BuildContext context, InicioController c) async {
    await c.confirmarDestino();
    if (!context.mounted) return;
    await Navigator.of(context).pushNamed(
      AppRoutes.percurso,
      arguments: PercursoArgs(destino: c.escolhido!, evitar: c.evitar),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<InicioController>();
    final f = Formatters.of(context);
    final l10n = f.l10n;
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Semantics(header: true, child: Text(l10n.appTitulo))),
      body: switch (c.estado) {
        EstadoCarga.carregando => Carregando(l10n.inicioCarregando),
        EstadoCarga.erro => ErroComRetry(erro: c.erro, aoTentar: c.carregar),
        EstadoCarga.pronto => ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(l10n.inicioIntro, style: tema.textTheme.bodyLarge),
              ),
              TituloSecao(l10n.inicioParaOnde),
              if (c.destinos.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(l10n.inicioNenhumCaminho),
                ),
              for (final d in c.destinos)
                RadioListTile<Destino>(
                  value: d,
                  groupValue: c.escolhido,
                  onChanged: c.escolher,
                  title: Text(d.destino),
                  subtitle: Text(l10n.inicioSaindoDe(d.origem)),
                  secondary: const Icon(Icons.place_outlined),
                ),
              const SizedBox(height: 8),
              TituloSecao(l10n.inicioOQueEvitar),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                child: Text(l10n.inicioSalvoNoCelular, style: tema.textTheme.bodyMedium),
              ),
              for (final o in Obstaculo.values)
                CheckboxListTile(
                  value: c.evitar.contains(o),
                  onChanged: (v) => c.alternar(o, v ?? false),
                  title: Text(f.obstaculo(o)),
                  subtitle: Text(f.descricaoObstaculo(o)),
                  secondary: Icon(o.icone),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  onPressed: c.podeContinuar ? () => _verCaminhos(context, c) : null,
                  icon: const Icon(Icons.route),
                  label: Text(l10n.inicioVerCaminhos),
                ),
              ),
            ],
          ),
      },
    );
  }
}
