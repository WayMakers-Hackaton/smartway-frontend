import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/models.dart';

/// Ícone e cor de cada status. O texto vem do i18n (Formatters.status).
/// Na tela, o status sempre aparece com ícone + texto, nunca só a cor.
extension StatusVisual on Status {
  IconData get icone => switch (this) {
        Status.acessivel => Icons.check_circle,
        Status.barreira => Icons.block,
        Status.desatualizado => Icons.history,
        Status.semInformacao => Icons.help_outline,
      };

  /// Símbolo branco dentro do círculo colorido (lista e mapa).
  IconData get simbolo => switch (this) {
        Status.acessivel => Icons.check,
        Status.barreira => Icons.block,
        Status.desatualizado => Icons.schedule,
        Status.semInformacao => Icons.question_mark,
      };

  Color get cor => switch (this) {
        Status.acessivel => CoresStatus.acessivel,
        Status.barreira => CoresStatus.barreira,
        Status.desatualizado => CoresStatus.desatualizado,
        Status.semInformacao => CoresStatus.semInformacao,
      };

  /// Fundo claro da mesma cor; o texto na [cor] continua acima de 4.5:1.
  Color get fundo => Color.alphaBlend(cor.withAlpha(26), Colors.white);
}
