import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:smartway/controllers/inicio_controller.dart';
import 'package:smartway/controllers/percurso_controller.dart';
import 'package:smartway/controllers/registrar_controller.dart';
import 'package:smartway/models/models.dart';
import 'package:smartway/services/api/smartway_api_service.dart';
import 'package:smartway/services/storage/perfil_service.dart';
import 'package:smartway/views/inicio/inicio_view.dart';
import 'package:smartway/views/percurso/percurso_view.dart';
import 'package:smartway/views/registrar/registrar_view.dart';

import '../helpers/app_teste.dart';

void main() {
  const par = Destino(origem: 'Terminal', destino: 'Praça Central');

  // O cache de tiles do flutter_map pede a pasta de cache ao path_provider,
  // que não existe no teste. Aponta para uma pasta temporária.
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    final cache = Directory.systemTemp.createTempSync('smartway_tiles');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => cache.path,
    );
  });

  Future<(SmartWayApiService, PerfilService)> abrirInicio(WidgetTester tester) async {
    final api = apiMock();
    final perfil = await perfilVazio();
    await tester.pumpWidget(comApp(
      ChangeNotifierProvider(
        create: (_) => InicioController(api, perfil)..carregar(),
        child: const InicioView(),
      ),
      api: api,
      perfil: perfil,
    ));
    await tester.pumpAndSettle();
    return (api, perfil);
  }

  Future<void> abrirRegistrar(WidgetTester tester, Trecho trecho) async {
    final api = apiMock();
    final perfil = await perfilVazio();
    await tester.pumpWidget(comApp(
      ChangeNotifierProvider(
        create: (_) => RegistrarController(api, trecho)..carregarHistorico(),
        child: const RegistrarView(),
      ),
      api: api,
      perfil: perfil,
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('Início mostra o destino e salva o perfil no aparelho', (tester) async {
    final (_, perfil) = await abrirInicio(tester);

    expect(find.text('Para onde você vai?'), findsOneWidget);
    expect(find.text('Praça Central'), findsOneWidget);
    expect(find.text('Saindo de: Terminal'), findsOneWidget);

    await tester.tap(find.text('Cadeira de rodas'));
    await tester.tap(find.text('Degraus'));
    await tester.tap(find.text('Trechos sem informação'));
    await tester.pumpAndSettle();
    expect(perfil.deslocamento, Deslocamento.cadeiraDeRodas);
    expect(perfil.evitar, {Obstaculo.degrau});
    expect(perfil.evitarSemInformacao, isTrue);
  });

  testWidgets('Início sem internet avisa e deixa tentar de novo, sem travar', (tester) async {
    final api = SmartWayApiService(
      baseUrl: 'https://x/api',
      cliente: MockClient((_) => Future.error(const SocketException('sem rede'))),
    );
    final perfil = await perfilVazio();
    await tester.pumpWidget(comApp(
      ChangeNotifierProvider(
        create: (_) => InicioController(api, perfil)..carregar(),
        child: const InicioView(),
      ),
      api: api,
      perfil: perfil,
    ));
    await tester.pumpAndSettle();

    expect(find.textContaining('Sem conexão com o servidor'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsOneWidget);
    final botao = tester.widget<FilledButton>(
        find.ancestor(of: find.text('Ver condições do caminho'), matching: find.byType(FilledButton)));
    expect(botao.onPressed, isNull);
  });

  testWidgets('Início cumpre alvos de toque, rótulos e contraste', (tester) async {
    final handle = tester.ensureSemantics();
    await abrirInicio(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('Percurso compara caminhos e lê status e motivos', (tester) async {
    final api = apiMock();
    final perfil = await perfilVazio();
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(comApp(
      ChangeNotifierProvider(
        create: (_) => PercursoController(
          api,
          par,
          const Perfil(
            deslocamento: Deslocamento.cadeiraDeRodas,
            evitar: {Obstaculo.degrau, Obstaculo.semRampa},
            evitarSemInformacao: true,
          ),
        )..carregar(),
        child: const PercursoView(),
      ),
      api: api,
      perfil: perfil,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Terminal → Praça Central'), findsOneWidget);
    expect(find.text('Cadeira de rodas · evitar degraus, falta de rampa e trechos sem informação'),
        findsOneWidget);
    expect(find.text('2 sem confirmação'), findsOneWidget);

    // Abre no caminho sem barreira; o mais curto tem a escadaria.
    expect(find.text('Rampa da Rua das Flores'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Pela Rua das Flores, 455 m, sem barreiras, 2 trechos sem confirmação'),
      findsOneWidget,
    );

    await tester.tap(find.text('Caminho mais curto'));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(RegExp(r'^Escadaria da Rua Sete\. Barreira\. degrau, sem rampa\. visto em')),
      findsOneWidget,
    );
    expect(find.text('Registrar o que encontrei'), findsOneWidget);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));

    // A Av. Central fica no fim da lista. Arrastar pegaria o mapa, então rola pela posição.
    final lista = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    lista.jumpTo(lista.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.text('Sem informação · ninguém registrou ainda'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('Demo: registrar no trecho desatualizado e ver o status mudar', (tester) async {
    final api = apiMock();
    final perfil = await perfilVazio();
    await tester.pumpWidget(comApp(
      ChangeNotifierProvider(
        create: (_) => PercursoController(api, par,
            const Perfil(evitar: {Obstaculo.degrau, Obstaculo.semRampa}))
          ..carregar(),
        child: const PercursoView(),
      ),
      api: api,
      perfil: perfil,
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('Desatualizado · último registro em'), findsOneWidget);

    await tester.tap(find.text('Rampa da Rua das Flores'));
    await tester.pumpAndSettle();
    expect(find.text('O que você encontrou?'), findsOneWidget);
    expect(find.text('Já vem com o último registro. Mude só o que estiver diferente.'),
        findsOneWidget);

    await tester.tap(find.text('Enviar observação'));
    await tester.pumpAndSettle();
    expect(find.text('Terminal → Praça Central'), findsOneWidget);
    expect(find.text('Observação registrada. Status atualizado.'), findsOneWidget);
    expect(find.textContaining('Desatualizado'), findsNothing);
    expect(find.textContaining('Acessível · visto em'), findsNWidgets(2));
  });

  testWidgets('Registrar sem registro exige as quatro respostas', (tester) async {
    const trecho = Trecho(
        id: 3, nome: 'Av. Central', coordenadas: [], comprimentoM: 200,
        status: Status.semInformacao, motivos: []);
    await abrirRegistrar(tester, trecho);

    expect(find.text('Sem informação: ninguém registrou ainda'), findsOneWidget);
    await tester.tap(find.text('Enviar observação'));
    await tester.pumpAndSettle();
    expect(find.text('Responda as quatro perguntas antes de enviar.'), findsOneWidget);
    expect(find.text('Escolha uma opção.'), findsWidgets);
  });

  testWidgets('Registrar já vem com o último registro e mostra o histórico', (tester) async {
    final handle = tester.ensureSemantics();
    final escadaria = (await apiMock().rotas(par, {Obstaculo.degrau})).first.trechos.first;
    await abrirRegistrar(tester, escadaria);

    expect(find.text('O que você encontrou?'), findsOneWidget);
    expect(find.text('Escadaria da Rua Sete'), findsOneWidget);
    expect(find.text('Barreira (degrau): último registro há 2 dias'), findsOneWidget);
    expect(find.text('Já vem com o último registro. Mude só o que estiver diferente.'),
        findsOneWidget);
    // Cada registro: data · hora, o que atrapalhava e a descrição.
    expect(find.textContaining(RegExp(r'^\d{2}/\d{2}/\d{4} · \d{2}:\d{2}$')), findsNWidgets(2));
    expect(find.text('Tem degrau, sem rampa'), findsNWidgets(2));
    expect(find.text('Escadaria sem rampa.'), findsOneWidget);
    expect(find.text('Registro anterior da escadaria.'), findsOneWidget);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
