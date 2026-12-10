import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

import '../../core/config/app_config.dart';

/// Lê do Firebase Remote Config, na abertura do app, se é para usar o mock.
///
/// Serve de plano B na demo: se o back cair, liga `usar_mock` no console,
/// publica e reabre o app, sem gerar outro APK. `api_url` troca o endereço do
/// back (ex.: IP novo do notebook). Chave que não existe no console não muda
/// nada; a regra de cada uma está em [ConfigApi.comRemoto].
///
/// Nunca impede o app de abrir: sem `google-services.json`, sem rede ou com
/// qualquer erro, fica o --dart-define (ou o último valor já baixado).
class ConfigRemotaService {
  ConfigRemotaService._();

  static const chaveUsarMock = 'usar_mock';
  static const chaveApiUrl = 'api_url';

  /// Quanto a abertura do app espera pelo console.
  static const _espera = Duration(seconds: 5);

  static Future<ConfigApi> carregar() async {
    final doBuild = ConfigApi.doBuild();
    if (!AppConfig.usarConfigRemota) return doBuild;
    try {
      // Sem opções: lê o google-services.json (via plugin do Gradle). Sem ele, lança.
      await Firebase.initializeApp();
      final rc = FirebaseRemoteConfig.instance;
      await rc.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: _espera,
        // O padrão é 12 h: a troca no console demoraria horas para chegar.
        // Só busca uma vez por abertura, então fica longe da cota.
        minimumFetchInterval: Duration.zero,
      ));
      try {
        await rc.fetchAndActivate().timeout(_espera);
      } catch (e) {
        debugPrint('Remote Config: sem resposta, segue com o último valor ($e)');
      }
      return doBuild.comRemoto(
        usarMock: _doConsole(rc, chaveUsarMock)?.asBool(),
        apiUrl: _doConsole(rc, chaveApiUrl)?.asString(),
      );
    } catch (e) {
      debugPrint('Remote Config desligado, vale o --dart-define ($e)');
      return doBuild;
    }
  }

  /// O valor só conta se veio do console (agora ou numa abertura anterior).
  static RemoteConfigValue? _doConsole(FirebaseRemoteConfig rc, String chave) {
    final valor = rc.getValue(chave);
    return valor.source == ValueSource.valueRemote ? valor : null;
  }
}
