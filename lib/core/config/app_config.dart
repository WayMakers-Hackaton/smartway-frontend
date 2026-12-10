// Configuração de build, via --dart-define.
//
//   flutter run                                                         -> API de develop
//   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api     -> back local (emulador Android)
//   flutter run --dart-define=USE_MOCK=true                             -> mock (sem rede)
//   flutter run --dart-define=REMOTE_CONFIG=false                       -> ignora o Firebase
//
// Na abertura, o Firebase Remote Config pode ligar o mock e trocar a URL
// (ver ConfigRemotaService). O que vale de fato está em [ConfigApi].

class AppConfig {
  AppConfig._();

  /// API de develop, a que o app usa por padrão. A de produção ainda não está no ar.
  static const apiDevelop = 'https://smartway-develop.devopsenac.com/api';

  static const _apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: apiDevelop);
  static const _useMock = String.fromEnvironment('USE_MOCK');
  static const _remoteConfig = String.fromEnvironment('REMOTE_CONFIG');

  /// O mock só entra com USE_MOCK=true.
  static bool get usarMock => _useMock == 'true';

  /// Base da API, sem barra no final.
  static String get apiUrl => semBarraFinal(_apiBaseUrl.trim());

  /// REMOTE_CONFIG=false: só o --dart-define vale (ex.: testar com o back local
  /// enquanto o console aponta para outro servidor).
  static bool get usarConfigRemota => _remoteConfig != 'false';

  static String semBarraFinal(String url) =>
      url.endsWith('/') ? url.substring(0, url.length - 1) : url;
}

/// Mock ou API real, já resolvido na abertura do app: o --dart-define com o que
/// veio do Remote Config por cima.
class ConfigApi {
  const ConfigApi({required this.usarMock, required this.apiUrl});

  /// Só o que veio no build.
  factory ConfigApi.doBuild() => ConfigApi(usarMock: AppConfig.usarMock, apiUrl: AppConfig.apiUrl);

  final bool usarMock;
  final String apiUrl;

  /// Aplica o que veio do console. O console só liga o mock: `usarMock` false
  /// ou null deixa como o APK foi gerado (quem gerou com USE_MOCK=true continua
  /// no mock). Null ou URL vazia mantém a URL do build.
  ConfigApi comRemoto({bool? usarMock, String? apiUrl}) {
    final url = apiUrl?.trim() ?? '';
    return ConfigApi(
      usarMock: this.usarMock || (usarMock ?? false),
      apiUrl: url.isEmpty ? this.apiUrl : AppConfig.semBarraFinal(url),
    );
  }
}
