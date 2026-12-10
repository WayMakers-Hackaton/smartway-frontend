import 'package:flutter/material.dart';

import '../../../models/models.dart';
import '../status_visual.dart';

/// Círculo na cor do status com o símbolo em branco, igual na lista e no mapa.
/// É só visual: quem usa põe o nome do status em texto ao lado ou na semântica.
class MarcaStatus extends StatelessWidget {
  const MarcaStatus(this.status, {super.key, this.tamanho = 32});

  final Status status;
  final double tamanho;

  @override
  Widget build(BuildContext context) => Container(
        width: tamanho,
        height: tamanho,
        decoration: BoxDecoration(
          color: status.cor,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Icon(status.simbolo, color: Colors.white, size: tamanho * 0.58),
      );
}
