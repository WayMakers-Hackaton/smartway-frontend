import 'package:flutter/material.dart';

import 'app_scope.dart';
import 'config.dart';
import 'dados/perfil_store.dart';
import 'dados/smartway_api.dart';
import 'telas/inicio_tela.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final perfil = await PerfilStore.abrir();
  runApp(SmartWayApp(api: SmartWayApi.daConfig(), perfil: perfil));
}

class SmartWayApp extends StatelessWidget {
  const SmartWayApp({super.key, required this.api, required this.perfil});

  final SmartWayApi api;
  final PerfilStore perfil;

  @override
  Widget build(BuildContext context) {
    final esquema = ColorScheme.fromSeed(seedColor: const Color(0xFF0B57D0));
    return AppScope(
      api: api,
      perfil: perfil,
      child: MaterialApp(
        title: 'SmartWay',
        debugShowCheckedModeBanner: false,
        // Faixa "MOCK" no canto para ninguém confundir na demo.
        builder: (context, child) => Config.usarMock
            ? Banner(
                message: 'MOCK',
                location: BannerLocation.topEnd,
                child: child!,
              )
            : child!,
        theme: ThemeData(
          colorScheme: esquema,
          useMaterial3: true,
          materialTapTargetSize: MaterialTapTargetSize.padded,
          visualDensity: VisualDensity.standard,
        ),
        home: const InicioTela(),
      ),
    );
  }
}
