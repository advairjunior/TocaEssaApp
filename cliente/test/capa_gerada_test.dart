import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/telas/capa_gerada.dart';

void main() {
  test('a mesma música tem sempre as mesmas cores; outras mudam', () {
    expect(coresDaCapa('Tempo Perdido'), coresDaCapa('Tempo Perdido'));
    expect(coresDaCapa('tempo perdido '), coresDaCapa('Tempo Perdido'));
    final variadas = {
      for (final musica in [
        'Evidências',
        'Asa Branca',
        'Sozinho',
        'Anunciação'
      ])
        coresDaCapa(musica).first,
    };
    expect(variadas.length, greaterThan(1));
  });

  testWidgets('disco redondo com gradiente cônico no tamanho pedido',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Center(child: CapaGerada(semente: 'Tempo Perdido', tamanho: 56)),
    ));

    expect(tester.getSize(find.byType(CapaGerada)), const Size(56, 56));
    final caixa = tester.widget<DecoratedBox>(find
        .descendant(
            of: find.byType(CapaGerada), matching: find.byType(DecoratedBox))
        .first);
    final decoracao = caixa.decoration as BoxDecoration;
    expect(decoracao.shape, BoxShape.circle);
    expect(decoracao.gradient, isA<SweepGradient>());
  });
}
