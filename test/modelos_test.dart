import 'package:flutter_test/flutter_test.dart';
import 'package:smartway/modelos/modelos.dart';

void main() {
  test('lê a rota no formato real do back (seção 8.6)', () {
    final rota = Rota.fromJson({
      'id': 1,
      'nome': 'Caminho mais curto',
      'origem': 'Terminal',
      'destino': 'Praça Central',
      'trechos': [
        {
          'id': 2,
          'nome': 'Escadaria da Rua Sete',
          'coordenadas': [
            [-49.0661, -26.9194],
            [-49.0656, -26.9194]
          ],
          'comprimentoM': 60,
          'status': 'BARREIRA',
          'motivos': ['DEGRAU', 'SEM_RAMPA'],
          'ultimaObservacao': {
            'id': 2,
            'trechoId': 2,
            'observadoEm': '2026-12-07T00:31:00.000000-03:00',
            'piso': 'REGULAR',
            'temDegrau': true,
            'temRampa': false,
            'bloqueado': false,
            'descricao': 'Escadaria sem rampa.'
          }
        },
        {
          'id': 3,
          'nome': 'Av. Central',
          'coordenadas': [
            [-49.065, -26.9194],
            [-49.063, -26.9194]
          ],
          'comprimentoM': 200,
          'status': 'SEM_INFORMACAO',
          'motivos': [],
          'ultimaObservacao': null
        }
      ],
      'resumo': {
        'totalMetros': 260,
        'porStatus': {'ACESSIVEL': 0, 'BARREIRA': 1, 'DESATUALIZADO': 0, 'SEM_INFORMACAO': 1}
      }
    });

    final escadaria = rota.trechos.first;
    expect(escadaria.status, Status.barreira);
    expect(escadaria.motivos, [Obstaculo.degrau, Obstaculo.semRampa]);
    expect(escadaria.coordenadas.first, (lng: -49.0661, lat: -26.9194));
    expect(escadaria.ultimaObservacao!.observadoEm.toUtc(), DateTime.utc(2026, 12, 7, 3, 31));
    expect(rota.trechos.last.ultimaObservacao, isNull);
    expect(rota.resumo.quantos(Status.barreira), 1);
  });

  test('evitar vai em maiúsculas, separado por vírgula e sem vírgula no final', () {
    expect(evitarParaApi({Obstaculo.semRampa, Obstaculo.degrau}), 'DEGRAU,SEM_RAMPA');
    expect(evitarParaApi({}), '');
  });

  test('descrição vazia vira null no POST', () {
    const nova = NovaObservacao(
        piso: Piso.semCalcada, temDegrau: false, temRampa: true, bloqueado: false, descricao: '   ');
    expect(nova.toJson(), {
      'piso': 'SEM_CALCADA',
      'temDegrau': false,
      'temRampa': true,
      'bloqueado': false,
      'descricao': null,
    });
  });
}
