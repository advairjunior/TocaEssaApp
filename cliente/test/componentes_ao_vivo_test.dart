import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/telas/componentes_ao_vivo.dart';

Future<void> _mostrar(WidgetTester tester, Widget filho,
    {bool semMovimento = false}) async {
  await tester.pumpWidget(MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: semMovimento),
      child: Scaffold(body: Center(child: filho)),
    ),
  ));
}

void main() {
  for (final (nome, widget) in [
    ('ponto ao vivo', const PontoAoVivo()),
    ('equalizador', const EqualizadorAoVivo()),
  ]) {
    testWidgets('$nome pulsa de tempos em tempos e para entre os pulsos',
        (tester) async {
      await _mostrar(tester, widget);

      // Pulso curto ao aparecer…
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);
      // …que termina: não trava a tela nem gasta bateria à toa.
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);

      // E volta sozinho depois.
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
    });

    testWidgets('$nome fica parado para quem pediu menos movimento',
        (tester) async {
      await _mostrar(tester, widget, semMovimento: true);

      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isFalse);
    });
  }

  testWidgets('o ponto ocupa só o próprio tamanho: o halo não afasta o texto',
      (tester) async {
    await _mostrar(tester, const PontoAoVivo(tamanho: 7));
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.getSize(find.byType(PontoAoVivo)), const Size(7, 7));
    await tester.pumpAndSettle();
  });
}
