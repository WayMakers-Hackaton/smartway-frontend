import 'package:flutter/material.dart';

/// Tema do app: faixa azul com linha amarela no topo, botões largos de 56 dp,
/// alvos de toque de 48 dp (padded) e Material 3.
class AppTheme {
  AppTheme._();

  /// Azul do cabeçalho e dos botões. Texto branco sobre ele passa de 7:1.
  static const azul = Color(0xFF1A46B8);
  static const azulClaro = Color(0xFFE8EEFC);
  static const amarelo = Color(0xFFFFC72C);
  static const cinzaFundo = Color(0xFFF1F3F7);
  static const cinzaBorda = Color(0xFFB4BAC6);

  /// Texto secundário sobre o azul (contraste > 6:1).
  static const textoSobreAzul = Color(0xFFDCE4FF);

  static ThemeData get claro {
    final cores = ColorScheme.fromSeed(
      seedColor: azul,
      primary: azul,
      onPrimary: Colors.white,
      surface: Colors.white,
    );
    return ThemeData(
      colorScheme: cores,
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.white,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(64, 48)),
          backgroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected) ? azul : cinzaFundo),
          foregroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected) ? Colors.white : cores.onSurface),
          side: const WidgetStatePropertyAll(BorderSide(color: cinzaFundo, width: 2)),
          shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
          textStyle: const WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.w600)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

/// Cores de status com contraste >= 4.5:1 sobre branco (WCAG AA para texto).
class CoresStatus {
  CoresStatus._();

  static const acessivel = Color(0xFF1E6B26);
  static const barreira = Color(0xFFB3261E);
  static const desatualizado = Color(0xFF8A5100);
  static const semInformacao = Color(0xFF4A4F57);
}
