import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../models/models.dart';
import '../../shared/status_visual.dart';

/// Distância, veredito e contagem de trechos por status de um caminho.
class ResumoRota extends StatelessWidget {
  const ResumoRota({super.key, required this.rota, required this.perfilVazio});

  final Rota rota;
  final bool perfilVazio;

  @override
  Widget build(BuildContext context) {
    final f = Formatters.of(context);
    final l10n = f.l10n;
    final tema = Theme.of(context);
    final r = rota.resumo;
    final incertos = r.quantos(Status.desatualizado) + r.quantos(Status.semInformacao);
    final (IconData icone, String veredito) = r.quantos(Status.barreira) > 0
        ? (Icons.block, l10n.percursoVereditoBarreira)
        : incertos > 0
            ? (Icons.info_outline, l10n.percursoVereditoIncerto)
            : (Icons.check_circle_outline, l10n.percursoVereditoAcessivel);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.percursoResumo(rota.nome, f.distancia(r.totalMetros), rota.trechos.length),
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
                if (r.quantos(s) > 0)
                  Semantics(
                    label: l10n.percursoContagemSemantica(r.quantos(s), f.status(s).toLowerCase()),
                    excludeSemantics: true,
                    child: Chip(
                      avatar: Icon(s.icone, color: s.cor, size: 18),
                      label: Text(l10n.percursoContagem(r.quantos(s), f.status(s))),
                      side: BorderSide(color: s.cor),
                    ),
                  ),
            ],
          ),
          if (perfilVazio) ...[
            const SizedBox(height: 12),
            Text(l10n.percursoPerfilVazio, style: tema.textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}
