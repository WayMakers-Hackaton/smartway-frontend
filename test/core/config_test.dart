import 'package:flutter_test/flutter_test.dart';
import 'package:smartway/core/config/app_config.dart';
import 'package:smartway/services/api/mock/mock_backend.dart';
import 'package:smartway/services/api/smartway_api_service.dart';

void main() {
  const apiReal = ConfigApi(usarMock: false, apiUrl: 'http://10.0.2.2:8080/api');

  test('chave que não existe no console mantém o build', () {
    final config = apiReal.comRemoto();
    expect(config.usarMock, isFalse);
    expect(config.apiUrl, 'http://10.0.2.2:8080/api');
  });

  test('usar_mock=true no console liga o mock no APK da API real', () {
    expect(apiReal.comRemoto(usarMock: true).usarMock, isTrue);
    expect(apiReal.comRemoto(usarMock: false).usarMock, isFalse);
  });

  test('usar_mock=false no console não força a API real em quem está no mock', () {
    const mock = ConfigApi(usarMock: true, apiUrl: 'http://10.0.2.2:8080/api');
    expect(mock.comRemoto(usarMock: false).usarMock, isTrue);
  });

  test('api_url do console troca o endereço, sem barra no final', () {
    expect(apiReal.comRemoto(apiUrl: ' https://smartway.exemplo.com/api/ ').apiUrl,
        'https://smartway.exemplo.com/api');
  });

  test('api_url vazia no console mantém a do build', () {
    expect(apiReal.comRemoto(apiUrl: '  ').apiUrl, 'http://10.0.2.2:8080/api');
  });

  test('daConfig: mock usa o servidor falso, API real usa a URL', () {
    expect(SmartWayApiService.daConfig(apiReal.comRemoto(usarMock: true)).baseUrl,
        MockBackend.baseUrl);
    expect(SmartWayApiService.daConfig(apiReal.comRemoto(apiUrl: 'https://outro/api')).baseUrl,
        'https://outro/api');
  });

  test('sem --dart-define: API de develop, sem barra no final, e o Remote Config ligado', () {
    final build = ConfigApi.doBuild();
    expect(build.usarMock, isFalse);
    expect(build.apiUrl, 'https://smartway-develop.devopsenac.com/api');
    expect(AppConfig.usarConfigRemota, isTrue);
  });
}
