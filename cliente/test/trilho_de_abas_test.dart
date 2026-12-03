import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';
import 'package:toca_essa_app/telas/componentes_trilho.dart';

Future<List<int>> _mostrar(WidgetTester tester,
    {int selecionada = 0, double largura = 390}) async {
  final tocadas = <int>[];
  addTearDown(tester.view.reset);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(largura, 800);
  await tester.pumpWidget(MaterialApp(
    theme: TemaTocaEssa.escuro,
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: TrilhoDeAbas(
          abas: const [
            AbaDoTrilho('Pendentes', quantidade: 4, chamativa: true),
            AbaDoTrilho('Fila', quantidade: 0),
            AbaDoTrilho('Histórico', quantidade: 12),
          ],
          selecionada: selecionada,
          selecionar: tocadas.add,
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return tocadas;
}

void main() {
  testWidgets('trilho em pílula com o realce sob a aba escolhida',
      (tester) async {
    await _mostrar(tester, selecionada: 1);

    final realce = tester.getRect(find.byKey(TrilhoDeAbas.chaveDoRealce));
    final fila = tester.getCenter(find.text('Fila'));
    expect(realce.contains(fila), isTrue);
    expect(tester.getSize(find.byType(TrilhoDeAbas)).height,
        greaterThanOrEqualTo(44));
    expect(find.text('4'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
  });

  testWidgets(
      'tocar numa aba avisa qual foi e o leitor de tela sabe a escolhida',
      (tester) async {
    final tocadas = await _mostrar(tester);

    await tester.tap(find.text('Histórico'));
    expect(tocadas, [2]);
    expect(
        tester.getSemantics(find.text('Pendentes')),
        containsSemantics(
            isSelected: true,
            isButton: true,
            hasTapAction: true,
            label: 'Pendentes 4'));
  });

  testWidgets('cabe em celular de 360px sem quebrar os rótulos',
      (tester) async {
    await _mostrar(tester, largura: 360);

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.text('Pendentes')).height,
        tester.getSize(find.text('Fila')).height);
  });
}
