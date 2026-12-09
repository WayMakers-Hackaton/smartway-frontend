import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../models/models.dart';
import '../status_visual.dart';

/// Selo de status: ícone + texto sobre fundo claro da mesma cor.
class SeloStatus extends StatelessWidget {
  const SeloStatus(this.status, {super.key});

  final Status status;

  @override
  Widget build(BuildContext context) {
    final f = Formatters.of(context);
    final rotulo = f.status(status);
    return Semantics(
      label: f.l10n.statusSemantico(rotulo),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Color.alphaBlend(status.cor.withAlpha(26), Colors.white),
          border: Border.all(color: status.cor, width: 1.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(status.icone, color: status.cor, size: 18),
            const SizedBox(width: 4),
            Text(rotulo, style: TextStyle(color: status.cor, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
