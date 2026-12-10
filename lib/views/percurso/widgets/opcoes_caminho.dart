import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/percurso_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/models.dart';
import '../../shared/status_visual.dart';

/// Cartões lado a lado para comparar os caminhos: nome, distância e barreiras.
class OpcoesCaminho extends StatelessWidget {
  const OpcoesCaminho({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<PercursoController>();
    return Padding(
      padding: const EdgeInsets.all(16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            for (final r in c.rotas)
              Expanded(
                child: _Opcao(
                  rota: r,
                  selecionada: r.id == c.rota?.id,
                  avisarSemConfirmacao: c.perfil.evitarSemInformacao,
                  aoTocar: () => c.selecionar(r),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Opcao extends StatelessWidget {
  const _Opcao({
    required this.rota,
    required this.selecionada,
    required this.avisarSemConfirmacao,
    required this.aoTocar,
  });

  final Rota rota;
  final bool selecionada;
  final bool avisarSemConfirmacao;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final f = Formatters.of(context);
    final tema = Theme.of(context);
    final r = rota.resumo;
    final barreiras = f.l10n.percursoBarreiras(r.quantos(Status.barreira));
    final avisar = avisarSemConfirmacao && r.semConfirmacao > 0;
    final semConfirmacao = avisar ? f.l10n.percursoSemConfirmacao(r.semConfirmacao) : null;
    final pequeno = tema.textTheme.bodySmall;
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: BorderSide(
        color: selecionada ? AppTheme.azul : AppTheme.cinzaBorda,
        width: selecionada ? 2 : 1,
      ),
    );

    return Semantics(
      button: true,
      selected: selecionada,
      inMutuallyExclusiveGroup: true,
      label: [
        rota.nome,
        f.distancia(r.totalMetros),
        barreiras,
        if (avisar) f.l10n.percursoSemConfirmacaoSemantica(r.semConfirmacao),
      ].join(', '),
      onTap: aoTocar,
      excludeSemantics: true,
      child: Material(
        color: selecionada ? AppTheme.azulClaro : Colors.white,
        shape: forma,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: aoTocar,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(rota.nome,
                    style: tema.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(children: [
                    TextSpan(
                      text: '${f.distancia(r.totalMetros)} · ',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(
                      text: barreiras,
                      style: r.quantos(Status.barreira) > 0
                          ? TextStyle(color: Status.barreira.cor, fontWeight: FontWeight.w700)
                          : null,
                    ),
                  ]),
                  style: pequeno,
                ),
                if (semConfirmacao != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Status.desatualizado.icone, size: 14, color: Status.desatualizado.cor),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(semConfirmacao,
                            style: pequeno?.copyWith(color: Status.desatualizado.cor)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
