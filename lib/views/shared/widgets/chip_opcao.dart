import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Chip de opção: marcado fica com borda azul grossa, fundo azul-claro e texto
/// em negrito (não depende só da cor). O leitor de tela anuncia "selecionado".
class ChipOpcao extends StatelessWidget {
  const ChipOpcao({
    super.key,
    required this.rotulo,
    required this.selecionado,
    required this.aoMudar,
    this.comCheck = true,
  });

  final String rotulo;
  final bool selecionado;
  final ValueChanged<bool> aoMudar;
  final bool comCheck;

  @override
  Widget build(BuildContext context) => FilterChip(
        label: Text(rotulo),
        selected: selecionado,
        onSelected: aoMudar,
        showCheckmark: comCheck,
        checkmarkColor: AppTheme.azul,
        selectedColor: AppTheme.azulClaro,
        backgroundColor: Colors.white,
        shape: const StadiumBorder(),
        side: BorderSide(
          color: selecionado ? AppTheme.azul : AppTheme.cinzaBorda,
          width: selecionado ? 2 : 1,
        ),
        labelStyle: TextStyle(
          color: selecionado ? AppTheme.azul : Theme.of(context).colorScheme.onSurface,
          fontWeight: selecionado ? FontWeight.w700 : FontWeight.w400,
        ),
      );
}
