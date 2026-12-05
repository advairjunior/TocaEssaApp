import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toca_essa_app/infraestrutura/api_toca_essa.dart';
import 'package:toca_essa_app/main.dart';
import 'package:toca_essa_app/telas/componentes_vidro.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';

void main() {
  testWidgets('aviso no palco: ícone, título e texto num cartão com luz',
      (tester) async {
    // Texto miúdo, como no navegador: o texto curto não enche o cartão.
    tester.platformDispatcher.textScaleFactorTestValue = .5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(MaterialApp(
      theme: TemaTocaEssa.escuro,
      home: const Scaffold(
        body: Center(
          child: SizedBox(
            width: 360,
            child: AvisoNoPalco(
              icone: Icons.link_off_rounded,
              titulo: 'Cifra não encontrada',
              descricao: 'Peça o link de novo.',
            ),
          ),
        ),
      ),
    ));

    final cartao = find.byType(CartaoVidro);
    expect(find.descendant(of: cartao, matching: find.byType(FeixesDeLuz)),
        findsOneWidget);
    final meio = tester.getCenter(cartao).dx;
    expect(tester.getCenter(find.byIcon(Icons.link_off_rounded)).dx,
        closeTo(meio, 1));
    expect(tester.getCenter(find.text('Cifra não encontrada')).dx,
        closeTo(meio, 1));
    expect(find.text('Peça o link de novo.'), findsOneWidget);
  });

  testWidgets('show pelo código sem servidor não mostra o erro técnico',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        '/publico/ABC234';
    addTearDown(
        tester.binding.platformDispatcher.clearDefaultRouteNameTestValue);
    await tester.pumpWidget(TocaEssaApp(
      api: ApiTocaEssa(
        enderecoBase: 'http://teste',
        cliente: MockClient(
            (_) async => throw http.ClientException('Failed to fetch')),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível conectar'), findsOneWidget);
    expect(find.textContaining('ClientException'), findsNothing);
    expect(find.text('Confira a internet e tente de novo.'), findsOneWidget);
    // Mesmo aviso no palco das outras telas, com o Voltar abaixo.
    expect(
        find.ancestor(
            of: find.text('Não foi possível conectar'),
            matching: find.byType(AvisoNoPalco)),
        findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Voltar'), findsOneWidget);
  });
}
