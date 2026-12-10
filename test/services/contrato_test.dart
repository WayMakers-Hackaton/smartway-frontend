import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:smartway/models/models.dart';
import 'package:smartway/services/api/mock/mock_backend.dart';
import 'package:smartway/services/api/smartway_api_service.dart';

import '../fixtures/contrato.dart';

/// Cliente que responde com o JSON do contrato e guarda o que o app pediu.
class _ApiDoContrato {
  _ApiDoContrato(this.respostas);

  /// Caminho (sem /api) -> (status, corpo).
  final Map<String, (int, String)> respostas;
  final pedidos = <http.Request>[];

  late final api = SmartWayApiService(
    baseUrl: 'http://back/api',
    cliente: MockClient((req) async {
      pedidos.add(req);
      final (status, corpo) = respostas[req.url.path.replaceFirst('/api', '')]!;
      return http.Response.bytes(utf8.encode(corpo), status,
          headers: {'content-type': 'application/json'});
    }),
  );
}

/// Caminhos das chaves de um JSON, ex.: "[].trechos[].ultimaObservacao.piso".
Set<String> _chaves(Object? json, [String base = '']) => switch (json) {
      Map() => {
          for (final e in json.entries) ...{'$base.${e.key}', ..._chaves(e.value, '$base.${e.key}')},
        },
      List() => {for (final item in json) ..._chaves(item, '$base[]')},
      _ => <String>{},
    };

void main() {
  const par = Destino(origem: 'Terminal', destino: 'Praça Central');

  group('o app lê o JSON do contrato', () {
    test('GET /destinos do develop: só o nome, saindo do Terminal', () async {
      final c = _ApiDoContrato({'/destinos': (200, destinosJson)});
      expect(await c.api.destinos(), [par]);
    });

    test('GET /destinos com origem e destino também é aceito', () async {
      final c = _ApiDoContrato({'/destinos': (200, destinosComOrigemJson)});
      expect(await c.api.destinos(), [par]);
    });

    test('evitar vazio fica fora da URL e /trechos manda o mesmo evitar', () async {
      final c = _ApiDoContrato({'/rotas': (200, '[]'), '/trechos': (200, '[]')});
      expect(await c.api.rotas(par, {}), isEmpty, reason: 'par sem rota devolve []');
      expect(c.pedidos.last.url.queryParameters,
          {'origem': 'Terminal', 'destino': 'Praça Central'});
      expect(c.pedidos.last.url.query, contains('Pra%C3%A7a'), reason: 'ç em UTF-8');

      await c.api.trechos({Obstaculo.pisoIrregular, Obstaculo.bloqueio});
      expect(c.pedidos.last.url.queryParameters, {'evitar': 'BLOQUEIO,PISO_IRREGULAR'});
      await c.api.trechos({});
      expect(c.pedidos.last.url.hasQuery, isFalse);
    });

    test('GET /rotas manda origem, destino e evitar e lê caminhos, trechos e resumo', () async {
      final c = _ApiDoContrato({'/rotas': (200, rotasJson)});
      final rotas = await c.api.rotas(par, {Obstaculo.semRampa, Obstaculo.degrau});

      expect(c.pedidos.single.url.queryParameters,
          {'origem': 'Terminal', 'destino': 'Praça Central', 'evitar': 'DEGRAU,SEM_RAMPA'});

      expect(rotas.map((r) => r.id), [1, 2]);
      final curto = rotas.first;
      expect(curto.trechos.map((t) => t.id), [2, 5, 3], reason: 'ordem do percurso');
      expect(curto.trechos.map((t) => t.status),
          [Status.barreira, Status.acessivel, Status.semInformacao]);
      expect(curto.trechos.first.motivos, [Obstaculo.degrau, Obstaculo.semRampa]);
      expect(curto.trechos.first.coordenadas.first, (lng: -49.0661, lat: -26.9194),
          reason: 'a API manda [lng, lat]');
      expect(curto.trechos.last.ultimaObservacao, isNull);
      expect(curto.resumo.totalMetros, 325);
      expect(curto.resumo.quantos(Status.barreira), 1);

      final flores = rotas.last;
      expect(flores.trechos.first.status, Status.desatualizado);
      expect(flores.trechos.first.motivos, isEmpty);
      expect(flores.trechos[1].ultimaObservacao!.descricao, isNull);
      expect(flores.resumo.semConfirmacao, 2, reason: 'DESATUALIZADO + SEM_INFORMACAO');
    });

    test('GET /rotas sem nada a evitar não manda o parâmetro', () async {
      final c = _ApiDoContrato({'/rotas': (200, '[]')});
      expect(await c.api.rotas(par, {}), isEmpty);
      expect(c.pedidos.single.url.queryParameters.containsKey('evitar'), isFalse);
    });

    test('GET /trechos/{id}/observacoes do mais recente para o mais antigo', () async {
      final c = _ApiDoContrato({'/trechos/2/observacoes': (200, observacoesJson)});
      final historico = await c.api.historico(2);
      expect(historico.map((o) => o.id), [2, 1]);
      expect(historico.first.observadoEm, DateTime.utc(2026, 12, 7, 19, 15, 17, 123, 456));
    });

    test('POST manda JSON com Content-Type, sem data nem autor, e lê o 201', () async {
      final c = _ApiDoContrato({'/trechos/2/observacoes': (201, observacaoCriadaJson)});
      final criada = await c.api.registrar(
        2,
        const NovaObservacao(
          piso: Piso.regular,
          temDegrau: false,
          temRampa: true,
          bloqueado: false,
          descricao: '  Rampa livre e piso em boas condições  ',
        ),
      );

      final pedido = c.pedidos.single;
      expect(pedido.method, 'POST');
      expect(pedido.headers['content-type'], startsWith('application/json'));
      expect(jsonDecode(pedido.body), {
        'piso': 'REGULAR',
        'temDegrau': false,
        'temRampa': true,
        'bloqueado': false,
        'descricao': 'Rampa livre e piso em boas condições',
      });
      expect(criada.id, 6);
      expect(criada.trechoId, 2);
    });

    test('erro tratado traz a mensagem e o campo do back', () async {
      final c = _ApiDoContrato({'/trechos/2/observacoes': (400, erroJson)});
      await expectLater(
        c.api.historico(2),
        throwsA(isA<ApiErro>()
            .having((e) => e.tipo, 'tipo', TipoErroApi.api)
            .having((e) => e.mensagem, 'mensagem', 'Informe true ou false.')
            .having((e) => e.campo, 'campo', 'temRampa')
            .having((e) => e.statusCode, 'status', 400)),
      );
    });

    test('erro no formato do Spring vira erro HTTP genérico com o código', () async {
      final c = _ApiDoContrato({'/trechos/2/observacoes': (415, erroSpringJson)});
      await expectLater(
        c.api.historico(2),
        throwsA(isA<ApiErro>()
            .having((e) => e.tipo, 'tipo', TipoErroApi.http)
            .having((e) => e.mensagem, 'mensagem', isNull)
            .having((e) => e.statusCode, 'status', 415)),
      );
    });
  });

  group('o mock devolve o mesmo formato do contrato', () {
    late http.Client mock;
    setUp(() => mock = MockBackend(latencia: Duration.zero).cliente());

    Future<Object?> pegar(String caminho) async =>
        jsonDecode(utf8.decode((await mock.get(Uri.parse('${MockBackend.baseUrl}$caminho'))).bodyBytes));

    test('mesmos destinos e mesmas chaves em rotas e observações', () async {
      expect(await pegar('/destinos'), jsonDecode(destinosJson));
      expect(
        _chaves(await pegar('/rotas?origem=Terminal&destino=Pra%C3%A7a%20Central&evitar=DEGRAU,SEM_RAMPA')),
        _chaves(jsonDecode(rotasJson)),
      );
      expect(_chaves(await pegar('/trechos/2/observacoes')), _chaves(jsonDecode(observacoesJson)));
    });

    test('mesmas chaves nos dois formatos de erro', () async {
      expect(_chaves(await pegar('/trechos/99/observacoes')), _chaves(jsonDecode(erroJson)));
      expect(_chaves(await pegar('/rota')), _chaves(jsonDecode(erroSpringJson)));
    });

    test('mesmos status e motivos do seed (seção 6)', () async {
      final rotas = await pegar(
          '/rotas?origem=Terminal&destino=Pra%C3%A7a%20Central&evitar=DEGRAU,SEM_RAMPA') as List;
      final contrato = jsonDecode(rotasJson) as List;
      List<Object?> resumo(List rotas) => [
            for (final r in rotas) ...[
              r['resumo'],
              for (final t in r['trechos']) [t['id'], t['status'], t['motivos']],
            ],
          ];
      expect(resumo(rotas), resumo(contrato));
    });
  });
}
