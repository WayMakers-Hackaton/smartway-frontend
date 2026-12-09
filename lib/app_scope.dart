import 'package:flutter/widgets.dart';

import 'dados/perfil_store.dart';
import 'dados/smartway_api.dart';

/// Dá acesso à API e ao perfil em qualquer tela, sem pacote extra.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.api,
    required this.perfil,
    required super.child,
  });

  final SmartWayApi api;
  final PerfilStore perfil;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope não encontrado na árvore.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      api != oldWidget.api || perfil != oldWidget.perfil;
}
