import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';
import 'package:toca_essa_app/telas/chip_de_pedidos.dart';

Future<List<String>> _mostrar(WidgetTester tester,
    {required bool aberto, bool habilitado = true}) async {
  final toques = <String>[];
  await tester.pumpWidget(MaterialApp(
    theme: TemaTocaEssa.escuro,
    home: Scaffold(
      body: Center(
        child: ChipDePedidos(
          aberto: aberto,
          alternar: habilitado ? () => toques.add('alternou') : null,
        ),
      ),
    ),
  ));
  return toques;
}

void main() {
  testWidgets('aberto: pílula com ponto rosa e o estado escrito',
      (tester) async {
    final toques = await _mostrar(tester, aberto: true);

    expect(find.text('Pedidos abertos'), findsOneWidget);
    expect(find.byKey(ChipDePedidos.chaveDoPonto), findsOneWidget);
    final chip = find.byTooltip('Receber pedidos');
    expect(tester.getSize(chip).height, greaterThanOrEqualTo(44),
        reason: 'área de toque');
    expect(
        tester.getSemantics(find.byType(ChipDePedidos)),
        isSemantics(
            isToggled: true, hasToggledState: true, hasTapAction: true));

    await tester.tap(chip);
    expect(toques, ['alternou']);
  });

  testWidgets('pausado: sem o ponto, texto apagado', (tester) async {
    await _mostrar(tester, aberto: false);

    expect(find.text('Pedidos pausados'), findsOneWidget);
    expect(find.byKey(ChipDePedidos.chaveDoPonto), findsNothing);
    expect(tester.widget<Text>(find.text('Pedidos pausados')).style?.color,
        CoresTocaEssa.textoSecundario);
  });

  testWidgets('salvando: não aceita toque', (tester) async {
    final toques = await _mostrar(tester, aberto: true, habilitado: false);

    await tester.tap(find.byTooltip('Receber pedidos'));
    expect(toques, isEmpty);
  });
}
