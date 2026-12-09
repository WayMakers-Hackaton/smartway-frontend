import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartway/l10n/generated/app_localizations.dart';
import 'package:smartway/services/api/mock/mock_backend.dart';
import 'package:smartway/services/api/smartway_api_service.dart';
import 'package:smartway/services/storage/perfil_service.dart';

/// API apontando para o mock, sem latência.
SmartWayApiService apiMock() => SmartWayApiService(
    baseUrl: MockBackend.baseUrl, cliente: MockBackend(latencia: Duration.zero).cliente());

Future<PerfilService> perfilVazio() async {
  SharedPreferences.setMockInitialValues({});
  return PerfilService.abrir();
}

/// Envolve um widget com os providers e o i18n do app.
Widget comApp(Widget child, {required SmartWayApiService api, required PerfilService perfil}) =>
    MultiProvider(
      providers: [
        Provider<SmartWayApiService>.value(value: api),
        Provider<PerfilService>.value(value: perfil),
      ],
      child: MaterialApp(
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: child,
      ),
    );
