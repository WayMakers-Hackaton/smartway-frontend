import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'services/api/smartway_api_service.dart';
import 'services/config/config_remota_service.dart';
import 'services/storage/perfil_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (perfil, config) = await (PerfilService.abrir(), ConfigRemotaService.carregar()).wait;
  runApp(
    MultiProvider(
      providers: [
        // Mock ou API real: --dart-define, com o Remote Config por cima.
        Provider<ConfigApi>.value(value: config),
        Provider<SmartWayApiService>(create: (_) => SmartWayApiService.daConfig(config)),
        Provider<PerfilService>.value(value: perfil),
      ],
      child: const SmartWayApp(),
    ),
  );
}
