import 'package:flutter_test/flutter_test.dart';
import 'package:smartway/controllers/inicio_controller.dart';
import 'package:smartway/controllers/percurso_controller.dart';
import 'package:smartway/controllers/registrar_controller.dart';
import 'package:smartway/core/utils/estado_carga.dart';
import 'package:smartway/models/models.dart';

import '../helpers/app_teste.dart';

void main() {
  const par = Destino(origem: 'Terminal', destino: 'Praça Central');

  test('InicioController carrega destinos e salva o perfil', () async {
    final perfil = await perfilVazio();
    final c = InicioController(apiMock(), perfil);
    await c.carregar();
    expect(c.estado, EstadoCarga.pronto);
    expect(c.escolhido, par);

    await c.alternar(Obstaculo.degrau, true);
    expect(perfil.evitar, {Obstaculo.degrau});
    await c.confirmarDestino();
    expect(perfil.ultimoDestino, par);
  });

  test('PercursoController traz os dois caminhos', () async {
    final c = PercursoController(apiMock(), par, {Obstaculo.degrau});
    await c.carregar();
    expect(c.estado, EstadoCarga.pronto);
    expect(c.rotas, hasLength(2));
    expect(c.rotas.first.trechos.first.status, Status.barreira);
  });

  test('RegistrarController exige as quatro respostas e envia', () async {
    final api = apiMock();
    final trecho = (await api.rotas(par, {})).first.trechos.last; // Av. Central
    final c = RegistrarController(api, trecho);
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
}
