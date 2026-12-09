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

  test('destinos vem como [{origem, destino}]', () async {
    expect(await api.destinos(), [par]);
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

  test('sem conexão vira mensagem amigável', () async {
    final offline = SmartWayApiService(
      baseUrl: 'http://x/api',
      cliente: _ClienteOffline(),
    );
    await expectLater(offline.destinos(), throwsA(isA<ApiErro>()));
  });
}

class _ClienteOffline extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      Future.error(http.ClientException('offline'));
}
