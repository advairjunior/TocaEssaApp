import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';
import 'package:toca_essa_app/telas/pilha_de_pendentes.dart';

Future<void> _mostrar(WidgetTester tester, {required int naPilha}) async {
  addTearDown(tester.view.reset);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  await tester.pumpWidget(MaterialApp(
    theme: TemaTocaEssa.escuro,
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          PilhaDePendentes(
            naPilha: naPilha,
            topo: const SizedBox(
                height: 120, child: Text('Pedido do topo', key: Key('topo'))),
          ),
          const Text('Depois da pilha', key: Key('depois')),
        ]),
      ),
    ),
  ));
}

void main() {
  testWidgets('com mais pedidos, duas camadas aparecem por trás do topo',
      (tester) async {
    await _mostrar(tester, naPilha: 3);

    expect(find.text('Pedido do topo'), findsOneWidget);
    expect(find.byKey(PilhaDePendentes.chaveDaCamada), findsNWidgets(2));
    expect(
        find.text('deslize → aceita · ← recusa · +3 na pilha'), findsOneWidget);
    // As camadas espiam abaixo do topo, sem cobrir o que vem depois.
    final topo = tester.getRect(find.byKey(const Key('topo')));
    final camadas = find.byKey(PilhaDePendentes.chaveDaCamada);
    for (final camada in camadas.evaluate()) {
      expect(tester.getRect(find.byWidget(camada.widget)).bottom,
          greaterThan(topo.bottom));
    }
    final ultimaCamada = tester.getRect(camadas.last).bottom;
    expect(tester.getRect(find.byKey(const Key('depois'))).top,
        greaterThan(ultimaCamada));
  });

  testWidgets('o topo é opaco: as camadas não aparecem através do vidro',
      (tester) async {
    await _mostrar(tester, naPilha: 2);

    final fundos = tester
        .widgetList<DecoratedBox>(find.ancestor(
            of: find.byKey(const Key('topo')),
            matching: find.byType(DecoratedBox)))
        .map((caixa) => (caixa.decoration as BoxDecoration).color);
    expect(fundos, contains(CoresTocaEssa.fundo));
  });

  testWidgets('com um pedido a mais, uma camada só', (tester) async {
    await _mostrar(tester, naPilha: 1);

    expect(find.byKey(PilhaDePendentes.chaveDaCamada), findsOneWidget);
    expect(
        find.text('deslize → aceita · ← recusa · +1 na pilha'), findsOneWidget);
  });

  testWidgets('sozinho, sem camadas e sem contagem', (tester) async {
    await _mostrar(tester, naPilha: 0);

    expect(find.byKey(PilhaDePendentes.chaveDaCamada), findsNothing);
    expect(find.text('deslize → aceita · ← recusa'), findsOneWidget);
  });
}
