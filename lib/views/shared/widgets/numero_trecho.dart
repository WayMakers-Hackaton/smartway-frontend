import 'package:flutter/material.dart';

import '../../../models/models.dart';
import '../status_visual.dart';

/// Círculo com o número do trecho, igual no mapa e na lista.
class NumeroTrecho extends StatelessWidget {
  const NumeroTrecho(this.numero, this.status, {super.key});

  final int numero;
  final Status status;

  @override
  Widget build(BuildContext context) => Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: status.cor,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Text('$numero',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      );
}
