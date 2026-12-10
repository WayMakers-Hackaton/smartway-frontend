import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';

/// Faixa azul do topo com a linha amarela embaixo, igual nas três telas.
class Cabecalho extends StatelessWidget {
  const Cabecalho({
    super.key,
    required this.titulo,
    this.tituloSemantica,
    this.subtitulo,
    this.voltar = false,
    this.grande = false,
    this.acoes = const [],
    this.child,
  });

  final String titulo;

  /// Texto lido pelo TalkBack no lugar do título (ex.: sem a seta "→").
  final String? tituloSemantica;
  final String? subtitulo;
  final bool voltar;

  /// Título maior, para a tela inicial.
  final bool grande;
  final List<Widget> acoes;

  /// Conteúdo extra embaixo do título (ex.: campo de destino).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final estiloTitulo = (grande ? texto.headlineSmall : texto.titleLarge)
        ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppTheme.azul,
          border: Border(bottom: BorderSide(color: AppTheme.amarelo, width: 4)),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(voltar ? 4 : 16, grande ? 24 : 8, 8, grande ? 20 : 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (voltar) const BackButton(color: Colors.white),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            label: tituloSemantica,
                            excludeSemantics: tituloSemantica != null,
                            child: Text(titulo, style: estiloTitulo),
                          ),
                          if (subtitulo != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                subtitulo!,
                                style: texto.bodyMedium?.copyWith(color: AppTheme.textoSobreAzul),
                              ),
                            ),
                        ],
                      ),
                    ),
                    ...acoes,
                  ],
                ),
                if (child != null)
                  Padding(padding: const EdgeInsets.only(top: 16, right: 8), child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
