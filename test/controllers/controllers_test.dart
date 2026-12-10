import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:smartway/controllers/inicio_controller.dart';
import 'package:smartway/controllers/percurso_controller.dart';
import 'package:smartway/controllers/registrar_controller.dart';
import 'package:smartway/core/utils/estado_carga.dart';
import 'package:smartway/models/models.dart';
import 'package:smartway/services/api/mock/mock_backend.dart';
import 'package:smartway/services/api/smartway_api_service.dart';

import '../helpers/app_teste.dart';

void main() {
  const par = Destino(origem: 'Terminal', destino: 'Praça Central');

  test('InicioController carrega destinos e salva o perfil', () async {
    final perfil = await perfilVazio();
    final c = InicioController(apiMock(), perfil);
    await c.carregar();
    expect(c.estado, EstadoCarga.pronto);
    expect(c.escolhido, par);
    expect(c.perfil.vazio, isTrue);

    await c.alternar(Obstaculo.degrau, true);
    await c.escolherDeslocamento(Deslocamento.cadeiraDeRodas, true);
    await c.alternarSemInformacao(true);
    expect(perfil.evitar, {Obstaculo.degrau});
    expect(perfil.deslocamento, Deslocamento.cadeiraDeRodas);
    expect(perfil.evitarSemInformacao, isTrue);

    await c.escolherDeslocamento(Deslocamento.cadeiraDeRodas, false);
    expect(perfil.deslocamento, isNull);

    await c.confirmarDestino();
    expect(perfil.ultimoDestino, par);
  });

  test('PercursoController abre no caminho sem barreira', () async {
    final c = PercursoController(apiMock(), par, const Perfil(evitar: {Obstaculo.degrau}));
    await c.carregar();
    expect(c.estado, EstadoCarga.pronto);
    expect(c.rotas, hasLength(2));
    expect(c.rotas.first.trechos.first.status, Status.barreira);
    expect(c.rota!.nome, 'Pela Rua das Flores');

    c.selecionar(c.rotas.first);
    await c.carregar();
    expect(c.rota!.nome, 'Caminho mais curto', reason: 'recarregar mantém a escolha');
  });

  test('PercursoController mantém o caminho pelo id, mesmo se a ordem mudar', () async {
    final backend = MockBackend(latencia: Duration.zero);
    var chamadas = 0;
    final cliente = MockClient((req) async {
      final resposta = await backend.responder(req);
      if (++chamadas == 1) return resposta;
      final invertido = (jsonDecode(utf8.decode(resposta.bodyBytes)) as List).reversed.toList();
      return http.Response.bytes(utf8.encode(jsonEncode(invertido)), 200,
          headers: {'content-type': 'application/json'});
    });
    final c = PercursoController(
        SmartWayApiService(baseUrl: MockBackend.baseUrl, cliente: cliente), par, const Perfil());
    await c.carregar();
    c.selecionar(c.rotas.last);
    await c.carregar();
    expect(c.rotas.first.nome, 'Pela Rua das Flores');
    expect(c.rota!.nome, 'Pela Rua das Flores');
  });

  test('PercursoController sem perfil fica no primeiro caminho', () async {
    final c = PercursoController(apiMock(), par, const Perfil());
    await c.carregar();
    expect(c.rota!.id, c.rotas.first.id);
  });

  test('RegistrarController exige as quatro respostas e envia', () async {
    final api = apiMock();
    final trecho = (await api.rotas(par, {})).first.trechos.last; // Av. Central
    final c = RegistrarController(api, trecho);
    expect(c.preenchidoComUltimo, isFalse);
    await c.carregarHistorico();
    expect(c.historico, isEmpty);

    expect(await c.enviar(''), isFalse);
    expect(c.tentouEnviar, isTrue);

    c
      ..definirPiso(Piso.irregular)
      ..definirDegrau(false)
      ..definirRampa(true)
      ..definirBloqueado(false);
    expect(await c.enviar('Buracos'), isTrue);

    final atualizado = (await api.rotas(par, {Obstaculo.pisoIrregular})).first.trechos.last;
    expect(atualizado.status, Status.barreira);
  });

  test('RegistrarController já vem com o último registro', () async {
    final api = apiMock();
    final escadaria = (await api.rotas(par, {})).first.trechos.first;
    final c = RegistrarController(api, escadaria);
    expect(c.preenchidoComUltimo, isTrue);
    expect(c.completo, isTrue);
    expect((c.piso, c.temDegrau, c.temRampa, c.bloqueado), (Piso.regular, true, false, false));

    // Confirmar sem mudar nada também vale como registro novo.
    expect(await c.enviar(''), isTrue);
  });
}
