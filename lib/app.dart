import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'l10n/generated/app_localizations.dart';

class SmartWayApp extends StatelessWidget {
  const SmartWayApp({super.key});

  @override
  Widget build(BuildContext context) {
    final usarMock = context.read<ConfigApi>().usarMock;
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitulo,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.claro,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Faixa "MOCK" no canto para ninguém confundir na demo (também quando o
      // Remote Config liga o mock).
      builder: (context, child) => usarMock
          ? Banner(message: 'MOCK', location: BannerLocation.topEnd, child: child!)
          : child!,
      initialRoute: AppRoutes.inicio,
      onGenerateRoute: AppRoutes.gerar,
    );
  }
}
