import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/inicio_controller.dart';
import '../../controllers/percurso_controller.dart';
import '../../controllers/registrar_controller.dart';
import '../../models/models.dart';
import '../../views/inicio/inicio_view.dart';
import '../../views/percurso/percurso_view.dart';
import '../../views/registrar/registrar_view.dart';

/// Argumentos da rota de percurso.
class PercursoArgs {
  const PercursoArgs({required this.destino, required this.evitar});

  final Destino destino;
  final Set<Obstaculo> evitar;
}

/// Rotas nomeadas. Cada tela recebe o seu controller (MVC) via Provider.
class AppRoutes {
  AppRoutes._();

  static const inicio = '/';
  static const percurso = '/percurso';
  static const registrar = '/registrar';

  static Route<dynamic> gerar(RouteSettings settings) {
    return MaterialPageRoute(
      settings: settings,
      builder: (context) => switch (settings.name) {
        percurso => ChangeNotifierProvider(
            create: (ctx) {
              final args = settings.arguments as PercursoArgs;
              return PercursoController(ctx.read(), args.destino, args.evitar)..carregar();
            },
            child: const PercursoView(),
          ),
        registrar => ChangeNotifierProvider(
            create: (ctx) =>
                RegistrarController(ctx.read(), settings.arguments as Trecho)..carregarHistorico(),
            child: const RegistrarView(),
          ),
        _ => ChangeNotifierProvider(
            create: (ctx) => InicioController(ctx.read(), ctx.read())..carregar(),
            child: const InicioView(),
          ),
      },
    );
  }
}
