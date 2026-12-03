import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/telas/componentes_vidro.dart';
import 'package:toca_essa_app/telas/fundo_toca_essa.dart';

Future<void> _mostrar(WidgetTester tester, VarianteFundoTocaEssa variante,
        {Widget filho = const Text('Conteúdo')}) =>
    tester.pumpWidget(MaterialApp(
      home: FundoTocaEssa(variante: variante, child: filho),
    ));

void main() {
  testWidgets('toda tela tem o fundo noturno, sem foto', (tester) async {
    for (final variante in VarianteFundoTocaEssa.values) {
      await _mostrar(tester, variante);

      expect(find.byType(FundoNoturno), findsOneWidget, reason: '$variante');
      expect(find.byType(Image), findsNothing, reason: '$variante');
      expect(find.text('Conteúdo'), findsOneWidget);
    }
  });

  testWidgets('só o palco, a porta de entrada, ganha os feixes de luz',
      (tester) async {
    await _mostrar(tester, VarianteFundoTocaEssa.palco);
    expect(find.byType(FeixesDeLuz), findsOneWidget);

    for (final variante in [
      VarianteFundoTocaEssa.bastidores,
      VarianteFundoTocaEssa.atmosfera,
    ]) {
      await _mostrar(tester, variante);
      expect(find.byType(FeixesDeLuz), findsNothing, reason: '$variante');
    }
  });

  testWidgets('o conteúdo por cima continua tocável', (tester) async {
    var acionado = false;
    await _mostrar(
      tester,
      VarianteFundoTocaEssa.palco,
      filho: Center(
        child: FilledButton(
          onPressed: () => acionado = true,
          child: const Text('Continuar'),
        ),
      ),
    );

    expect(tester.hasRunningAnimations, isFalse);
    await tester.tap(find.text('Continuar'));
    expect(acionado, isTrue);
  });
}
