import 'package:flutter/material.dart';

/// Título de seção marcado como cabeçalho para o leitor de tela.
class TituloSecao extends StatelessWidget {
  const TituloSecao(this.texto, {super.key, this.estilo, this.padding});

  final String texto;
  final TextStyle? estilo;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Padding(
        padding: padding ?? const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Semantics(
          header: true,
          child: Text(texto, style: estilo ?? Theme.of(context).textTheme.titleLarge),
        ),
      );
}
