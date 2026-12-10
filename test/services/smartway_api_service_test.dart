import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:smartway/services/api/mock/mock_backend.dart';
import 'package:smartway/services/api/smartway_api_service.dart';
import 'package:smartway/models/models.dart';

void main() {
  late MockBackend backend;
  late SmartWayApiService api;
  const par = Destino(origem: 'Terminal', destino: 'Praça Central');

  setUp(() {
    backend = MockBackend(latencia: Duration.zero);
    api = SmartWayApiService(baseUrl: MockBackend.baseUrl, cliente: backend.cliente());
  });

  test('destinos vem só com o nome, como no develop, e sai do Terminal', () async {
    expect(await api.destinos(), [par]);
  });

  test('trechos avalia todos com o mesmo evitar de rotas', () async {
    final comDegrau = await api.trechos({Obstaculo.degrau});
    expect(comDegrau.map((t) => t.id), [1, 2, 3, 4, 5]);
    expect(comDegrau.firstWhere((t) => t.id == 2).status, Status.barreira);
    expect((await api.trechos({})).firstWhere((t) => t.id == 2).status, Status.acessivel);
  });

  test('roteiro da demo: barreira, desatualizado e sem informação', () async {
    final rotas = await api.rotas(par, {Obstaculo.degrau, Obstaculo.semRampa});
    expect(rotas.map((r) => r.nome), ['Caminho mais curto', 'Pela Rua das Flores']);

    final curto = {for (final t in rotas[0].trechos) t.nome: t};
    expect(curto['Escadaria da Rua Sete']!.status, Status.barreira);
    expect(curto['Escadaria da Rua Sete']!.motivos, [Obstaculo.degrau, Obstaculo.semRampa]);
    expect(curto['Travessa da Rua Sete']!.status, Status.acessivel);
    expect(curto['Av. Central']!.status, Status.semInformacao);
    expect(rotas[0].resumo.totalMetros, 325);

    final flores = {for (final t in rotas[1].trechos) t.nome: t};
    expect(flores['Rampa da Rua das Flores']!.status, Status.desatualizado);
    expect(flores['Rampa da Rua das Flores']!.motivos, isEmpty);
    expect(flores['Rampa da Rua das Flores']!.ultimaObservacao, isNotNull);
    expect(rotas[1].resumo.totalMetros, 455);
    expect(rotas[0].resumo.porStatus, {
      Status.acessivel: 1, Status.barreira: 1, Status.desatualizado: 0, Status.semInformacao: 1,
    });
    expect(rotas[1].resumo.porStatus, {
      Status.acessivel: 1, Status.barreira: 0, Status.desatualizado: 1, Status.semInformacao: 1,
    });
  });

  test('roteiro do contrato: sem degrau e com rampa na escadaria tira a barreira da rota 1',
      () async {
    await api.registrar(2,
        const NovaObservacao(piso: Piso.regular, temDegrau: false, temRampa: true, bloqueado: false));
    final rotas = await api.rotas(par, {Obstaculo.degrau, Obstaculo.semRampa});
    expect(rotas[0].resumo.quantos(Status.barreira), 0);
  });

  test('DESATUALIZADO só a partir de 61 dias, contando o dia em São Paulo', () async {
    final hoje = DateTime.parse('2026-12-09T10:00:00-03:00');
    var agora = hoje;
    final mock = MockBackend(latencia: Duration.zero, agora: () => agora);
    final api = SmartWayApiService(baseUrl: MockBackend.baseUrl, cliente: mock.cliente());
    await api.registrar(5,
        const NovaObservacao(piso: Piso.regular, temDegrau: false, temRampa: true, bloqueado: false));
    Future<Status> travessa() async => (await api.rotas(par, {})).first.trechos[1].status;

    agora = hoje.add(const Duration(days: 60));
    expect(await travessa(), Status.acessivel);
    agora = hoje.add(const Duration(days: 61));
    expect(await travessa(), Status.desatualizado);
  });

  test('sem perfil, a escadaria não é barreira', () async {
    final rotas = await api.rotas(par, {});
    expect(rotas[0].trechos.first.status, Status.acessivel);
  });

  test('par sem rota devolve lista vazia', () async {
    expect(await api.rotas(const Destino(origem: 'X', destino: 'Y'), {}), isEmpty);
  });

  test('registrar muda o status e entra no topo do histórico', () async {
    final nova = await api.registrar(
        1,
        const NovaObservacao(
            piso: Piso.regular, temDegrau: false, temRampa: true, bloqueado: true, descricao: ' Obra '));
    expect(nova.descricao, 'Obra');

    final historico = await api.historico(1);
    expect(historico.first.id, nova.id);
    expect(historico, hasLength(2));

    final rotas = await api.rotas(par, {Obstaculo.bloqueio});
    final rampa = rotas[1].trechos.first;
    expect(rampa.status, Status.barreira);
    expect(rampa.motivos, [Obstaculo.bloqueio]);
  });

  test('erros no formato {erro, campo}', () async {
    await expectLater(
      api.historico(99),
      throwsA(isA<ApiErro>().having((e) => e.statusCode, 'status', 404).having((e) => e.campo, 'campo', 'id')),
    );

    final cliente = backend.cliente();
    final semCampo = await cliente.post(Uri.parse('${MockBackend.baseUrl}/trechos/1/observacoes'),
        headers: {'Content-Type': 'application/json'},
        body: '{"piso":"REGULAR","temDegrau":"true","temRampa":true,"bloqueado":false}');
    expect(semCampo.statusCode, 400);
    expect(semCampo.body, contains('temDegrau'));

    final semHeader = await cliente.post(Uri.parse('${MockBackend.baseUrl}/trechos/1/observacoes'),
        body: '{"piso":"REGULAR","temDegrau":true,"temRampa":true,"bloqueado":false}');
    expect(semHeader.statusCode, 415);

    final virgula = await cliente.get(Uri.parse(
        '${MockBackend.baseUrl}/rotas?origem=Terminal&destino=Pra%C3%A7a%20Central&evitar=DEGRAU,'));
    expect(virgula.statusCode, 400);
  });

  group('mock segue os erros do contrato (seções 3.2 e 3.5)', () {
    late http.Client cliente;
    setUp(() => cliente = backend.cliente());

    (int, Map<String, dynamic>) ler(http.Response r) =>
        (r.statusCode, jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>);

    Future<(int, Map<String, dynamic>)> postCru(String id, String corpo) async =>
        ler(await cliente.post(Uri.parse('${MockBackend.baseUrl}/trechos/$id/observacoes'),
            headers: {'Content-Type': 'application/json'}, body: corpo));

    Future<(int, Map<String, dynamic>)> getCru(String caminho) async =>
        ler(await cliente.get(Uri.parse('${MockBackend.baseUrl}$caminho')));

    // (status, erro, campo): records só comparam por valor quando os campos são simples.
    (int, Object?, Object?) erro((int, Map<String, dynamic>) r) =>
        (r.$1, r.$2['erro'], r.$2['campo']);
    Future<(int, Object?, Object?)> post(String id, String corpo) async =>
        erro(await postCru(id, corpo));
    Future<(int, Object?, Object?)> get(String caminho) async => erro(await getCru(caminho));

    const valido = '{"piso":"REGULAR","temDegrau":false,"temRampa":true,"bloqueado":false}';

    test('POST verifica id, corpo, trecho e campos nesta ordem', () async {
      expect(await post('abc', valido), (400, 'Valor inválido.', 'id'));
      expect(await post('99', '{piso'), (400, 'Envie um corpo JSON válido.', 'corpo'),
          reason: 'o corpo é lido antes de conferir o trecho');
      expect(await post('1', ''), (400, 'Envie um corpo JSON válido.', 'corpo'));
      expect(await post('99', valido), (404, 'Trecho não encontrado.', 'id'));
      expect(await post('1', '[]'), (400, 'Envie um objeto JSON.', 'corpo'));
      expect(await post('1', '{"temDegrau":false,"temRampa":true,"bloqueado":false}'),
          (400, 'Informe o piso como REGULAR, IRREGULAR ou SEM_CALCADA.', 'piso'));
      expect(await post('1', valido.replaceFirst('REGULAR', 'LISO')),
          (400, 'Use REGULAR, IRREGULAR ou SEM_CALCADA.', 'piso'));
      expect(await post('1', valido.replaceFirst('"bloqueado":false', '"bloqueado":null')),
          (400, 'Informe true ou false.', 'bloqueado'));
      expect(await post('1', valido.replaceFirst('}', ',"descricao":5}')),
          (400, 'Informe a descrição como texto.', 'descricao'));
      expect(await post('1', valido.replaceFirst('}', ',"descricao":"${'a' * 281}"}')),
          (400, 'A descrição pode ter até 280 caracteres.', 'descricao'));
    });

    test('POST ignora campos extras e usa a data do servidor', () async {
      final (status, corpo) =
          await postCru('1', valido.replaceFirst('}', ',"observadoEm":"2000-01-01T00:00:00-03:00","autor":"x"}'));
      expect(status, 201);
      expect(corpo.containsKey('autor'), isFalse);
      expect(corpo['observadoEm'], isNot(startsWith('2000')));
    });

    test('GET /rotas valida origem, destino e evitar', () async {
      expect(await get('/rotas?destino=X'), (400, 'Informe a origem.', 'origem'));
      expect(await get('/rotas?origem=%20&destino=X'),
          (400, 'Informe a origem.', 'origem'));
      expect(await get('/rotas?origem=Terminal'),
          (400, 'Informe o destino.', 'destino'));
      expect(await get('/rotas?origem=Terminal&destino=X&evitar=degrau'),
          (400, 'Opção de acessibilidade inválida.', 'evitar'));
    });

    test('GET /trechos/{id}/observacoes com id inválido', () async {
      expect(await get('/trechos/abc/observacoes'), (400, 'Valor inválido.', 'id'));
    });

    test('405 e rota inexistente vêm no formato do Spring, sem erro/campo', () async {
      final r = await cliente.delete(Uri.parse('${MockBackend.baseUrl}/trechos/1/observacoes'));
      expect(r.statusCode, 405);
      final (status, corpo) = await getCru('/rota');
      expect(status, 404);
      expect(corpo.keys, containsAll(['timestamp', 'status', 'error', 'path']));
      expect(corpo.containsKey('erro'), isFalse);
    });
  });

  test('sem rede, falha de TLS e timeout viram erro amigável', () async {
    Future<void> espera(Object falha, TipoErroApi tipo) => expectLater(
          SmartWayApiService(baseUrl: 'https://x/api', cliente: _ClienteQueFalha(falha)).destinos(),
          throwsA(isA<ApiErro>().having((e) => e.tipo, 'tipo', tipo)),
        );
    await espera(http.ClientException('offline'), TipoErroApi.semConexao);
    await espera(const SocketException('sem rede'), TipoErroApi.semConexao);
    await espera(const HandshakeException('certificado'), TipoErroApi.semConexao);
    await espera(TimeoutException('lento'), TipoErroApi.timeout);
  });
}

class _ClienteQueFalha extends http.BaseClient {
  _ClienteQueFalha(this.falha);
  final Object falha;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) => Future.error(falha);
}
