import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'services/api/smartway_api_service.dart';
import 'services/storage/perfil_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final perfil = await PerfilService.abrir();
  runApp(
    MultiProvider(
      providers: [
        // Mock ou API real, conforme --dart-define (ver AppConfig).
        Provider<SmartWayApiService>(create: (_) => SmartWayApiService.daConfig()),
        Provider<PerfilService>.value(value: perfil),
      ],
      child: const SmartWayApp(),
    ),
  );
}
