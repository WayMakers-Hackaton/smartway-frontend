import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/registrar_controller.dart';
import '../../../core/utils/estado_carga.dart';
import '../../../core/utils/formatters.dart';
import '../../shared/widgets/carregando.dart';
import '../../shared/widgets/erro_com_retry.dart';

/// Histórico do trecho, da observação mais recente para a mais antiga.
class HistoricoLista extends StatelessWidget {
  const HistoricoLista({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<RegistrarController>();
    final f = Formatters.of(context);
    return switch (c.estadoHistorico) {
      EstadoCarga.carregando => Carregando(f.l10n.historicoCarregando),
      EstadoCarga.erro => ErroComRetry(erro: c.erroHistorico, aoTentar: c.carregarHistorico),
      EstadoCarga.pronto when c.historico.isEmpty => Text(f.l10n.trechoSemRegistro),
      EstadoCarga.pronto => Column(
          children: [
            for (final o in c.historico)
              MergeSemantics(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_note),
                  title: Text(f.quando(o.observadoEm)),
                  subtitle: Text([
                    '${_maiuscula(f.condicao(o))}.',
                    if (o.descricao != null) '"${o.descricao}"',
                  ].join('\n')),
                ),
              ),
          ],
        ),
    };
  }

  static String _maiuscula(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
