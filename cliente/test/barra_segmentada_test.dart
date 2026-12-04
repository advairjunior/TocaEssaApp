import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';
import 'package:toca_essa_app/telas/barra_segmentada.dart';

Future<void> _mostrar(WidgetTester tester,
    {required int total, required int feitas}) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: BarraSegmentada(total: total, feitas: feitas),
      ),
    ),
  ));
}

Color? _cor(WidgetTester tester, Finder segmento) =>
    (tester.widget<DecoratedBox>(segmento).decoration as BoxDecoration).color;

void main() {
  testWidgets('um traço por música: as tocadas acesas em lavanda',
      (tester) async {
    await _mostrar(tester, total: 8, feitas: 3);

    final feitos = find.byKey(BarraSegmentada.chaveFeito);
    expect(feitos, findsNWidgets(3));
    expect(find.byKey(BarraSegmentada.chaveFalta), findsNWidgets(5));
    expect(_cor(tester, feitos.first), CoresTocaEssa.roxoClaro);
    // Os que faltam aparecem no fundo escuro (antes sumiam: 9% de branco).
    final falta = _cor(tester, find.byKey(BarraSegmentada.chaveFalta).first)!;
    expect(falta.a, greaterThanOrEqualTo(.15));
    // Cada traço tem altura de verdade (antes, 0: sumia na tela).
    expect(tester.getSize(feitos.first).height, 6);
    expect(tester.getSize(feitos.first).width, greaterThan(10));
  });

  testWidgets('completa, os traços ficam verdes', (tester) async {
    await _mostrar(tester, total: 3, feitas: 3);

    expect(_cor(tester, find.byKey(BarraSegmentada.chaveFeito).first),
        CoresTocaEssa.sucesso);
  });

  testWidgets('lista longa vira barra contínua, sem traços minúsculos',
      (tester) async {
    await _mostrar(tester, total: 60, feitas: 10);

    expect(find.byKey(BarraSegmentada.chaveFeito), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('sem músicas, nada quebra', (tester) async {
    await _mostrar(tester, total: 0, feitas: 0);

    expect(tester.takeException(), isNull);
  });
}
