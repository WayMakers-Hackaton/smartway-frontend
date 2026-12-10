import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../models/models.dart';
import '../../shared/widgets/marca_status.dart';

/// Uma linha da lista de trechos: status (ícone + texto), motivos e quando foi visto.
/// Tocar abre o Registrar, que mostra o histórico em cima.
class LinhaTrecho extends StatelessWidget {
  const LinhaTrecho({super.key, required this.trecho, required this.aoAbrir});

  final Trecho trecho;
  final VoidCallback aoAbrir;

  /// ["Barreira", "degrau, sem rampa", "visto em 07/12"]
  List<String> _detalhes(Formatters f) {
    final o = trecho.ultimaObservacao;
    return [
      f.status(trecho.status),
      if (trecho.motivos.isNotEmpty) f.motivos(trecho),
      // Desatualizado vem com motivos vazio: a data mostra de quando é a última informação.
      if (o == null)
        f.l10n.percursoNinguemRegistrou
      else if (trecho.status == Status.desatualizado)
        f.l10n.percursoUltimoRegistro(f.diaMes(o.observadoEm))
      else
        f.l10n.percursoVisto(f.diaMes(o.observadoEm)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final f = Formatters.of(context);
    final tema = Theme.of(context);
    final detalhes = _detalhes(f);

    return Semantics(
      button: true,
      label: [trecho.nome, ...detalhes].join('. '),
      onTap: aoAbrir,
      onTapHint: f.l10n.percursoTrechoDica,
      excludeSemantics: true,
      child: InkWell(
        onTap: aoAbrir,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                MarcaStatus(trecho.status),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trecho.nome,
                          style: tema.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(
                        detalhes.join(' · '),
                        style: tema.textTheme.bodyMedium
                            ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (trecho.status == Status.desatualizado)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      f.l10n.percursoHistorico,
                      style: tema.textTheme.labelLarge?.copyWith(
                        color: tema.colorScheme.primary,
                        decoration: TextDecoration.underline,
                      ),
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
