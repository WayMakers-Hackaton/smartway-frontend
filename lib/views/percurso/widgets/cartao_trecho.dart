import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../models/models.dart';
import '../../shared/status_visual.dart';
import '../../shared/widgets/numero_trecho.dart';
import '../../shared/widgets/selo_status.dart';

/// Cartão de um trecho: status, motivos, quando foi visto e atalho para registrar.
class CartaoTrecho extends StatelessWidget {
  const CartaoTrecho({super.key, required this.ordem, required this.trecho, required this.aoAbrir});

  final int ordem;
  final Trecho trecho;
  final VoidCallback aoAbrir;

  String _situacao(Formatters f) {
    final o = trecho.ultimaObservacao;
    if (o == null) return f.l10n.trechoSemRegistro;
    if (trecho.status == Status.desatualizado) {
      // Desatualizado vem com motivos vazio: mostra a última condição conhecida.
      return f.l10n.trechoUltimaInformacao(f.quando(o.observadoEm), f.condicao(o));
    }
    return f.l10n.trechoVisto(f.quando(o.observadoEm));
  }

  @override
  Widget build(BuildContext context) {
    final f = Formatters.of(context);
    final tema = Theme.of(context);
    final motivos = trecho.motivos.map(f.obstaculo).join(', ');
    final descricao = trecho.ultimaObservacao?.descricao;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: trecho.status.cor, width: 1.5),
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
                      label: f.l10n.percursoTrechoNumero(ordem),
                      excludeSemantics: true,
                      child: NumeroTrecho(ordem, trecho.status),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(trecho.nome, style: tema.textTheme.titleMedium)),
                    Text(f.distancia(trecho.comprimentoM), style: tema.textTheme.bodyMedium),
                  ],
                ),
                const SizedBox(height: 8),
                SeloStatus(trecho.status),
                if (motivos.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    f.l10n.percursoMotivo(motivos),
                    style: tema.textTheme.bodyLarge
                        ?.copyWith(color: trecho.status.cor, fontWeight: FontWeight.w600),
                  ),
                ],
                const SizedBox(height: 6),
                Text(_situacao(f), style: tema.textTheme.bodyMedium),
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
                    label: Text(f.l10n.registrarObservacao),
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
