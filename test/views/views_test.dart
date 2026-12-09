import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smartway/controllers/inicio_controller.dart';
import 'package:smartway/controllers/registrar_controller.dart';
import 'package:smartway/models/models.dart';
import 'package:smartway/views/inicio/inicio_view.dart';
import 'package:smartway/views/registrar/registrar_view.dart';

import '../helpers/app_teste.dart';

void main() {
  testWidgets('Início mostra o destino e salva o perfil no aparelho', (tester) async {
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

    expect(find.text('Praça Central'), findsOneWidget);
    expect(find.text('Saindo de Terminal'), findsOneWidget);

    await tester.tap(find.text('Degrau'));
    await tester.pumpAndSettle();
    expect(perfil.evitar, {Obstaculo.degrau});
  });

  testWidgets('Início cumpre alvos de toque, rótulos e contraste', (tester) async {
    final api = apiMock();
    final perfil = await perfilVazio();
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(comApp(
      ChangeNotifierProvider(
        create: (_) => InicioController(api, perfil)..carregar(),
        child: const InicioView(),
      ),
      api: api,
      perfil: perfil,
    ));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('Registrar exige as quatro respostas', (tester) async {
    final api = apiMock();
    final perfil = await perfilVazio();
    const trecho = Trecho(
        id: 3, nome: 'Av. Central', coordenadas: [], comprimentoM: 200,
        status: Status.semInformacao, motivos: []);
    await tester.pumpWidget(comApp(
      ChangeNotifierProvider(
        create: (_) => RegistrarController(api, trecho)..carregarHistorico(),
        child: const RegistrarView(),
      ),
      api: api,
      perfil: perfil,
    ));
    await tester.pumpAndSettle();

    final lista = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Ninguém registrou este trecho ainda.'), 300,
        scrollable: lista);
    await tester.tap(find.text('Enviar observação'));
    await tester.pumpAndSettle();
    expect(find.text('Responda as quatro perguntas antes de enviar.'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Como está o piso?'), -300, scrollable: lista);
    expect(find.text('Escolha uma opção.'), findsWidgets);
  });
}
