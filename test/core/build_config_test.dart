import 'package:flutter_test/flutter_test.dart';
import 'package:smartway/core/config/app_config.dart';
import 'package:smartway/services/config/config_remota_service.dart';

void main() {
  const verificarBuildCi = bool.fromEnvironment('CI_BUILD_CONFIG');

  test('APK da CI mantém a API compilada e ignora o Firebase', () async {
    const apiEsperada = String.fromEnvironment('EXPECTED_API_BASE_URL');
    expect(apiEsperada, isNotEmpty);
    expect(AppConfig.usarConfigRemota, isFalse);

    final config = await ConfigRemotaService.carregar();
    expect(config.apiUrl, apiEsperada);
    expect(config.usarMock, isFalse);
  }, skip: !verificarBuildCi);
}
