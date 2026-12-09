import 'package:flutter/material.dart';

/// Tema do app. Alvos de toque de 48 dp (padded) e cores do Material 3.
class AppTheme {
  AppTheme._();

  static const _semente = Color(0xFF0B57D0);

  static ThemeData get claro => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _semente),
        useMaterial3: true,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        visualDensity: VisualDensity.standard,
      );
}

/// Cores de status com contraste >= 4.5:1 sobre branco (WCAG AA para texto).
class CoresStatus {
  CoresStatus._();

  static const acessivel = Color(0xFF1E6B26);
  static const barreira = Color(0xFFB3261E);
  static const desatualizado = Color(0xFF8A5100);
  static const semInformacao = Color(0xFF4A4F57);
}
