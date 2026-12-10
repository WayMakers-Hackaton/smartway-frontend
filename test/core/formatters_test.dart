import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:smartway/core/utils/formatters.dart';
import 'package:smartway/l10n/generated/app_localizations_pt.dart';
import 'package:smartway/models/models.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));
  final f = Formatters(AppLocalizationsPt(), 'pt-BR');

  test('distância em m e km no padrão brasileiro', () {
    expect(f.distancia(650), '650 m');
    expect(f.distancia(1250), '1,3 km');
  });

  DateTime sp(String s) => DateTime.parse('$s-03:00');

  test('tempo desde a observação', () {
    final agora = sp('2026-12-09T10:00:00');
    expect(f.tempoDesde(sp('2026-12-09T00:01:00'), agora: agora), 'hoje');
    expect(f.tempoDesde(sp('2026-12-08T12:00:00'), agora: agora), 'ontem');
    expect(f.tempoDesde(sp('2026-11-27T12:00:00'), agora: agora), 'há 12 dias');
    expect(f.tempoDesde(sp('2026-09-13T16:15:17'), agora: agora), 'há cerca de 3 meses');
  });

  test('até 60 dias fica em dias, como o back (DESATUALIZADO só com 61)', () {
    final agora = sp('2026-12-09T10:00:00');
    expect(f.tempoDesde(sp('2026-10-10T10:00:00'), agora: agora), 'há 60 dias');
    expect(f.tempoDesde(sp('2026-10-09T10:00:00'), agora: agora), 'há cerca de 2 meses');
  });

  test('conta o dia em São Paulo, não em UTC', () {
    // 00:30 e 22:00 do dia anterior em São Paulo caem no mesmo dia em UTC.
    final agora = sp('2026-12-09T00:30:00');
    expect(f.tempoDesde(sp('2026-12-08T22:00:00'), agora: agora), 'ontem');
    expect(f.tempoDesde(DateTime.utc(2026, 12, 9, 1), agora: agora), 'ontem');
  });

  test('datas no formato dd/MM/yyyy, no horário de São Paulo', () {
    expect(f.dataHora(sp('2026-12-07T00:31:00')), '07/12/2026 às 00:31');
    expect(f.dataHora(DateTime.utc(2026, 12, 7, 3, 31)), '07/12/2026 às 00:31');
    expect(f.dataHoraCurta(sp('2026-09-12T14:20:00')), '12/09/2026 · 14:20');
    expect(f.data(sp('2026-09-12T23:59:00')), '12/09/2026');
    expect(f.diaMes(sp('2026-12-02T23:00:00')), '02/12');
  });

  test('motivo PISO_IRREGULAR num trecho sem calçada aparece como sem calçada', () {
    Trecho trecho(List<Obstaculo> motivos, Piso piso) => Trecho(
          id: 1, nome: 'x', coordenadas: const [], comprimentoM: 1,
          status: Status.barreira, motivos: motivos,
          ultimaObservacao: Observacao(
            id: 1, trechoId: 1, observadoEm: DateTime(2026), piso: piso,
            temDegrau: true, temRampa: true, bloqueado: false,
          ),
        );
    expect(f.motivos(trecho([Obstaculo.degrau, Obstaculo.pisoIrregular], Piso.semCalcada)),
        'degrau, sem calçada');
    expect(f.motivos(trecho([Obstaculo.pisoIrregular], Piso.irregular)), 'piso irregular');
  });

  test('lista do que evitar, como no subtítulo do percurso', () {
    expect(f.evitarLista(const Perfil()), '');
    expect(f.evitarLista(const Perfil(evitar: {Obstaculo.bloqueio, Obstaculo.degrau})),
        'degraus e bloqueios');
    expect(
      f.evitarLista(const Perfil(evitar: {Obstaculo.semRampa}, evitarSemInformacao: true)),
      'falta de rampa e trechos sem informação',
    );
  });

  test('histórico mostra só o que atrapalha', () {
    Observacao obs({bool degrau = false, bool rampa = true, Piso piso = Piso.regular}) =>
        Observacao(
          id: 1, trechoId: 1, observadoEm: DateTime(2026), piso: piso,
          temDegrau: degrau, temRampa: rampa, bloqueado: false,
        );
    expect(f.problemas(obs()), 'Sem obstáculos');
    expect(f.problemas(obs(degrau: true, rampa: false)), 'Tem degrau, sem rampa');
    expect(f.problemas(obs(piso: Piso.semCalcada)), 'Sem calçada');
  });
}
