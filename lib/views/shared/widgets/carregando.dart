import 'package:flutter/material.dart';

/// Indicador de carregamento com rótulo para o leitor de tela.
class Carregando extends StatelessWidget {
  const Carregando(this.rotulo, {super.key});

  final String rotulo;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: CircularProgressIndicator(semanticsLabel: rotulo),
        ),
      );
}
