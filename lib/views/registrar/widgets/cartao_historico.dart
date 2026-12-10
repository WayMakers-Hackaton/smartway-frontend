import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/registrar_controller.dart';
import '../../../core/utils/estado_carga.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/models.dart';
import '../../shared/status_visual.dart';
import '../../shared/widgets/carregando.dart';
import '../../shared/widgets/erro_com_retry.dart';
import '../../shared/widgets/titulo_secao.dart';

/// Cartão na cor do status: nome do trecho, situação atual e o histórico,
/// da observação mais recente para a mais antiga.
class CartaoHistorico extends StatelessWidget {
  const CartaoHistorico({super.key});

  static String _situacao(Formatters f, Trecho t) {
    final status = f.status(t.status);
    final o = t.ultimaObservacao;
    if (o == null) return f.l10n.registrarStatusSemRegistro(status);
    final tempo = f.tempoDesde(o.observadoEm);
    if (t.motivos.isEmpty) return f.l10n.registrarStatus(status, tempo);
    return f.l10n.registrarStatusMotivos(status, f.motivos(t), tempo);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<RegistrarController>();
    final f = Formatters.of(context);
    final tema = Theme.of(context);
    final t = c.trecho;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.status.fundo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.status.cor.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TituloSecao(t.nome, padding: EdgeInsets.zero),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(t.status.icone, size: 18, color: t.status.cor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _situacao(f, t),
                  style: tema.textTheme.bodyMedium
                      ?.copyWith(color: t.status.cor, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          switch (c.estadoHistorico) {
            EstadoCarga.carregando => Carregando(f.l10n.historicoCarregando),
            EstadoCarga.erro => ErroComRetry(erro: c.erroHistorico, aoTentar: c.carregarHistorico),
            EstadoCarga.pronto when c.historico.isEmpty => const SizedBox.shrink(),
            EstadoCarga.pronto => Column(
                children: [
                  Divider(height: 20, color: t.status.cor.withAlpha(60)),
                  for (final o in c.historico) _ItemHistorico(o),
                ],
              ),
          },
        ],
      ),
    );
  }
}

/// Um registro do histórico: data e hora, o que atrapalhava e a descrição.
class _ItemHistorico extends StatelessWidget {
  const _ItemHistorico(this.o);

  final Observacao o;

  @override
  Widget build(BuildContext context) {
    final f = Formatters.of(context);
    final tema = Theme.of(context);
    final estilo = tema.textTheme.bodyMedium;
    final descricao = o.descricao;
    return Semantics(
      label: [
        '${f.dataHora(o.observadoEm)}: ${f.condicao(o)}',
        if (descricao != null) descricao,
      ].join('. '),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                f.dataHoraCurta(o.observadoEm),
                style: tema.textTheme.bodySmall
                    ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
              ),
              Text(f.problemas(o), style: estilo?.copyWith(fontWeight: FontWeight.w700)),
              if (descricao != null) Text(descricao, style: estilo),
            ],
          ),
        ),
      ),
    );
  }
}
