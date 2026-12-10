import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:smartway/models/models.dart';

import '../fixtures/contrato.dart';

void main() {
  test('lê a rota no formato do contrato (seção 3.2)', () {
    final rotas = [
      for (final r in jsonDecode(rotasJson) as List) Rota.fromJson(r as Map<String, dynamic>),
    ];
    final rota = rotas.first;

    final escadaria = rota.trechos.first;
    expect(escadaria.status, Status.barreira);
    expect(escadaria.motivos, [Obstaculo.degrau, Obstaculo.semRampa]);
    expect(escadaria.coordenadas.first, (lng: -49.0661, lat: -26.9194));
    expect(escadaria.ultimaObservacao!.observadoEm.toUtc(),
        DateTime.utc(2026, 12, 7, 19, 15, 17, 123, 456));
    expect(rota.trechos.last.ultimaObservacao, isNull);
    expect(rota.resumo.quantos(Status.barreira), 1);
    expect(rota.resumo.porStatus.keys, unorderedEquals(Status.values),
        reason: 'porStatus traz sempre as 4 chaves');
  });

  test('datas com 0 a 6 casas nas frações de segundo', () {
    Observacao obs(String quando) => Observacao.fromJson({
          'id': 1, 'trechoId': 1, 'observadoEm': quando, 'piso': 'REGULAR',
          'temDegrau': false, 'temRampa': true, 'bloqueado': false, 'descricao': null,
        });
    expect(obs('2026-12-07T16:15:17-03:00').observadoEm, DateTime.utc(2026, 12, 7, 19, 15, 17));
    expect(obs('2026-12-07T16:15:17.5-03:00').observadoEm,
        DateTime.utc(2026, 12, 7, 19, 15, 17, 500));
    expect(obs('2026-12-07T16:15:17.123-03:00').observadoEm,
        DateTime.utc(2026, 12, 7, 19, 15, 17, 123));
    expect(obs('2026-12-07T16:15:17.123456-03:00').observadoEm,
        DateTime.utc(2026, 12, 7, 19, 15, 17, 123, 456));
  });

  test('evitar vai em maiúsculas, separado por vírgula e sem vírgula no final', () {
    expect(evitarParaApi({Obstaculo.semRampa, Obstaculo.degrau}), 'DEGRAU,SEM_RAMPA');
    expect(evitarParaApi({}), '');
  });

  test('descrição vazia fica fora do POST', () {
    const esperado = {
      'piso': 'SEM_CALCADA',
      'temDegrau': false,
      'temRampa': true,
      'bloqueado': false,
    };
    NovaObservacao nova(String? descricao) => NovaObservacao(
        piso: Piso.semCalcada, temDegrau: false, temRampa: true, bloqueado: false,
        descricao: descricao);
    expect(nova('   ').toJson(), esperado);
    expect(nova(null).toJson(), esperado);
  });

  test('destino da API: só o nome sai do Terminal; o par completo também vale', () {
    const par = Destino(origem: 'Terminal', destino: 'Praça Central');
    expect(Destino.daApi('Praça Central'), par);
    expect(Destino.daApi({'origem': 'Terminal', 'destino': 'Praça Central'}), par);
    expect(() => Destino.daApi(7), throwsFormatException);
  });
}
