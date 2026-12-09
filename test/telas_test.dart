import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartway/dados/mock_backend.dart';
import 'package:smartway/dados/perfil_store.dart';
import 'package:smartway/dados/smartway_api.dart';
import 'package:smartway/main.dart';
import 'package:smartway/app_scope.dart';
import 'package:smartway/modelos/modelos.dart';
import 'package:smartway/telas/registrar_tela.dart';

Future<(SmartWayApi, PerfilStore)> _deps() async {
  SharedPreferences.setMockInitialValues({});
  final api = SmartWayApi(
      baseUrl: MockBackend.baseUrl, cliente: MockBackend(latencia: Duration.zero).cliente());
  return (api, await PerfilStore.abrir());
}

void main() {
  testWidgets('Início mostra o destino e salva o perfil no aparelho', (tester) async {
    final (api, perfil) = await _deps();
    await tester.pumpWidget(SmartWayApp(api: api, perfil: perfil));
    await tester.pumpAndSettle();

    expect(find.text('Praça Central'), findsOneWidget);
    expect(find.text('Saindo de Terminal'), findsOneWidget);

    await tester.tap(find.text('Degrau'));
    await tester.pumpAndSettle();
    expect(perfil.evitar, {Obstaculo.degrau});
  });

  testWidgets('Registrar exige as quatro respostas', (tester) async {
    final (api, perfil) = await _deps();
    const trecho = Trecho(
        id: 3, nome: 'Av. Central', coordenadas: [], comprimentoM: 200,
        status: Status.semInformacao, motivos: []);
    await tester.pumpWidget(AppScope(
      api: api,
      perfil: perfil,
      child: const MaterialApp(home: RegistrarTela(trecho: trecho)),
    ));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Ninguém registrou este trecho ainda.'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Ninguém registrou este trecho ainda.'), findsOneWidget);
    await tester.ensureVisible(find.text('Enviar observação'));
    await tester.tap(find.text('Enviar observação'));
    await tester.pumpAndSettle();
    expect(find.text('Responda as quatro perguntas antes de enviar.'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Como está o piso?'), -300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Escolha uma opção.'), findsWidgets);
  });

  testWidgets('alvos de toque e contraste da tela inicial', (tester) async {
    final (api, perfil) = await _deps();
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(SmartWayApp(api: api, perfil: perfil));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
