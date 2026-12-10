import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';

/// Pergunta de escolha obrigatória (botões segmentados de 48 dp).
/// Mostra o erro com ícone + texto. [emLinha] põe a pergunta à esquerda e os
/// botões à direita (Sim/Não); sem ele, os botões ocupam a largura toda.
class PerguntaEscolha<T> extends StatelessWidget {
  const PerguntaEscolha({
    super.key,
    required this.titulo,
    required this.opcoes,
    required this.valor,
    required this.aoMudar,
    required this.faltando,
    this.erroApi,
    this.emLinha = false,
  });

  final String titulo;
  final List<(T, String)> opcoes;
  final T? valor;
  final ValueChanged<T?> aoMudar;
  final bool faltando;
  final String? erroApi;
  final bool emLinha;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final erro = erroApi ?? (faltando ? Formatters.of(context).l10n.escolhaUmaOpcao : null);
    final rotulo = Text(titulo, style: tema.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700));
    final botoes = SegmentedButton<T>(
      showSelectedIcon: false,
      emptySelectionAllowed: true,
      segments: [
        for (final (v, texto) in opcoes) ButtonSegment<T>(value: v, label: Text(texto)),
      ],
      selected: {if (valor != null) valor as T},
      onSelectionChanged: (s) => aoMudar(s.isEmpty ? null : s.first),
    );

    return Padding(
      padding: EdgeInsets.only(top: emLinha ? 12 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (emLinha)
            Row(children: [Expanded(child: rotulo), const SizedBox(width: 12), botoes])
          else ...[
            rotulo,
            const SizedBox(height: 8),
            SizedBox(width: double.infinity, child: botoes),
          ],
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
