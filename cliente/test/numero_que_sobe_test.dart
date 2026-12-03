import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/telas/numero_que_sobe.dart';

Future<void> _mostrar(WidgetTester tester, {bool semMovimento = false}) =>
    tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: semMovimento),
        child: const Scaffold(body: NumeroQueSobe(42)),
      ),
    ));

String _mostrado(WidgetTester tester) =>
    tester.widget<Text>(find.byType(Text)).data!;

void main() {
  testWidgets('sobe de zero até o valor, como um painel', (tester) async {
    await _mostrar(tester);

    await tester.pump(const Duration(milliseconds: 100));
    expect(int.parse(_mostrado(tester)), lessThan(42));
    await tester.pumpAndSettle();
    expect(_mostrado(tester), '42');
  });

  testWidgets('números da mesma largura: não pulam enquanto sobem',
      (tester) async {
    await _mostrar(tester);
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byType(Text)).style?.fontFeatures,
        contains(const FontFeature.tabularFigures()));
  });

  testWidgets('quem pediu menos movimento vê o valor na hora', (tester) async {
    await _mostrar(tester, semMovimento: true);

    expect(_mostrado(tester), '42');
  });
}
