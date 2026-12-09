import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';

/// Pergunta de escolha obrigatória (botões segmentados de 48 dp).
/// Começa sem resposta e mostra o erro com ícone + texto.
class PerguntaEscolha<T> extends StatelessWidget {
  const PerguntaEscolha({
    super.key,
    required this.titulo,
    required this.opcoes,
    required this.valor,
    required this.aoMudar,
    required this.faltando,
    this.erroApi,
  });

  final String titulo;
  final List<(T, String)> opcoes;
  final T? valor;
  final ValueChanged<T?> aoMudar;
  final bool faltando;
  final String? erroApi;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final erro = erroApi ?? (faltando ? Formatters.of(context).l10n.escolhaUmaOpcao : null);
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: tema.textTheme.titleMedium),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<T>(
              style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
              emptySelectionAllowed: true,
              segments: [
                for (final (v, rotulo) in opcoes) ButtonSegment<T>(value: v, label: Text(rotulo)),
              ],
              selected: {if (valor != null) valor as T},
              onSelectionChanged: (s) => aoMudar(s.isEmpty ? null : s.first),
            ),
          ),
          if (erro != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Semantics(
                liveRegion: true,
                child: Row(children: [
                  Icon(Icons.error_outline, size: 18, color: tema.colorScheme.error),
                  const SizedBox(width: 6),
                  Flexible(child: Text(erro, style: TextStyle(color: tema.colorScheme.error))),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}
