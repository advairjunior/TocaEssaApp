import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/telas/componentes.dart';

Widget _tela() => MaterialApp(
      home: Scaffold(
        body: ConteudoMobileEmLista(
          cabecalho: const [Text('Topo')],
          quantidade: 500,
          construir: (context, indice) =>
              SizedBox(height: 48, child: Text('Música $indice')),
          rodape: const [Text('Fim da lista')],
        ),
      ),
    );

void main() {
  testWidgets('só monta as linhas que aparecem na tela', (tester) async {
    await tester.pumpWidget(_tela());

    expect(find.text('Topo'), findsOneWidget);
    expect(find.text('Música 0'), findsOneWidget);
    expect(find.text('Música 499', skipOffstage: false), findsNothing);
    expect(find.text('Fim da lista', skipOffstage: false), findsNothing);
  });

  testWidgets('rolando, chega na última linha e no rodapé', (tester) async {
    await tester.pumpWidget(_tela());

    await tester.scrollUntilVisible(find.text('Fim da lista'), 2000);

    expect(find.text('Música 499'), findsOneWidget);
    expect(find.text('Música 0', skipOffstage: false), findsNothing);
  });
}
