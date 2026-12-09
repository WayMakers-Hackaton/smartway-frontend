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

  Color get cor => switch (this) {
        Status.acessivel => CoresStatus.acessivel,
        Status.barreira => CoresStatus.barreira,
        Status.desatualizado => CoresStatus.desatualizado,
        Status.semInformacao => CoresStatus.semInformacao,
      };
}

extension ObstaculoVisual on Obstaculo {
  IconData get icone => switch (this) {
        Obstaculo.degrau => Icons.stairs,
        Obstaculo.bloqueio => Icons.do_not_disturb_on,
        Obstaculo.semRampa => Icons.accessible_forward,
        Obstaculo.pisoIrregular => Icons.terrain,
      };
}
