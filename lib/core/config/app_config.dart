// Configuração de build, via --dart-define (seção 6 do contexto).
//
//   flutter run                                                    -> mock (sem API)
//   flutter run --dart-define=API_URL=http://10.0.2.2:8080/api     -> API real
//   flutter run --dart-define=API_URL=... --dart-define=USE_MOCK=true  -> força o mock

class AppConfig {
  AppConfig._();

  static const _apiUrl = String.fromEnvironment('API_URL');
  static const _useMock = String.fromEnvironment('USE_MOCK');

  /// Sem API_URL o app usa o mock; USE_MOCK=true/false decide explicitamente.
  static bool get usarMock => _useMock.isEmpty ? _apiUrl.isEmpty : _useMock == 'true';

  /// Base da API, sem barra no final. Padrão: localhost do PC visto do emulador Android.
  static String get apiUrl {
    final url = _apiUrl.isEmpty ? 'http://10.0.2.2:8080/api' : _apiUrl;
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }
}
