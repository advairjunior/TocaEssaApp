import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';
import 'package:toca_essa_app/telas/navegacao_flutuante.dart';

Future<void> _mostrar(WidgetTester tester, {double baixo = 0}) async {
  addTearDown(tester.view.reset);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  tester.view.padding = FakeViewPadding(bottom: baixo);
  await tester.pumpWidget(MaterialApp(
    theme: TemaTocaEssa.escuro,
    home: Scaffold(
      bottomNavigationBar: NavegacaoFlutuante(
        child: NavigationBar(
          selectedIndex: 0,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.queue_music), label: 'Fila'),
            NavigationDestination(icon: Icon(Icons.list), label: 'Setlist'),
          ],
        ),
      ),
    ),
  ));
}

void main() {
  testWidgets('a barra flutua numa cápsula, longe das bordas da tela',
      (tester) async {
    await _mostrar(tester);

    final barra = tester.getRect(find.byType(NavigationBar));
    expect(barra.left, greaterThanOrEqualTo(12));
    expect(barra.right, lessThanOrEqualTo(390 - 12));
    expect(barra.bottom, lessThanOrEqualTo(844 - 8));
    expect(barra.height, lessThanOrEqualTo(68));
    final recorte = tester.widget<ClipRRect>(find.descendant(
        of: find.byType(NavegacaoFlutuante), matching: find.byType(ClipRRect)));
    expect(recorte.borderRadius, BorderRadius.circular(RaioTocaEssa.pilula));
  });

  testWidgets('no iPhone, a cápsula fica acima da barra de gestos',
      (tester) async {
    await _mostrar(tester, baixo: 34);

    expect(tester.getRect(find.byType(NavigationBar)).bottom,
        lessThanOrEqualTo(844 - 34));
  });
}
