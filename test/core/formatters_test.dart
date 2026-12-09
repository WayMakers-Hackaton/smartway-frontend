import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:smartway/core/utils/formatters.dart';
import 'package:smartway/l10n/generated/app_localizations_pt.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));
  final f = Formatters(AppLocalizationsPt(), 'pt-BR');

  test('distância em m e km no padrão brasileiro', () {
    expect(f.distancia(650), '650 m');
    expect(f.distancia(1250), '1,3 km');
  });

  test('tempo desde a observação', () {
    final agora = DateTime(2026, 12, 9, 10);
    expect(f.tempoDesde(DateTime(2026, 12, 9, 1), agora: agora), 'hoje');
    expect(f.tempoDesde(DateTime(2026, 12, 8), agora: agora), 'ontem');
    expect(f.tempoDesde(DateTime(2026, 9, 13), agora: agora), 'há 87 dias');
  });

  test('data no formato dd/MM/yyyy', () {
    expect(f.dataHora(DateTime(2026, 12, 7, 0, 31)), '07/12/2026 às 00:31');
  });
}
