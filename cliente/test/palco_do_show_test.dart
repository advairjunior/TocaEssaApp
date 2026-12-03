import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/dominio/modelos.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';
import 'package:toca_essa_app/telas/componentes_vidro.dart';
import 'package:toca_essa_app/telas/palco_do_show.dart';
import 'package:toca_essa_app/telas/progresso_da_musica.dart';

GrupoPedidoMusical _tocando({List<String> solicitantes = const ['Bruno']}) =>
    GrupoPedidoMusical(
      pedidoRepresentativoId: '1',
      pedidoIds: const ['1'],
      apresentacaoId: '2',
      musica: 'Tempo Perdido',
      artista: 'Legião Urbana',
      status: StatusPedidoMusical.tocandoAgora,
      criadoEm: DateTime.utc(2026, 12, 3, 22),
      quantidadePedidos: solicitantes.length,
      solicitantes: solicitantes,
      tocandoDesde: DateTime.now().subtract(const Duration(seconds: 42)),
    );

Future<List<String>> _mostrar(WidgetTester tester,
    {String? proxima, double largura = 390}) async {
  final acoes = <String>[];
  addTearDown(tester.view.reset);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(largura, 844);
  await tester.pumpWidget(MaterialApp(
    theme: TemaTocaEssa.escuro,
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: PalcoDoShow(
          grupo: _tocando(),
          proxima: proxima,
          finalizar: () => acoes.add('finalizar'),
          abrirCifra: () => acoes.add('cifra'),
          escolherCifra: () => acoes.add('escolher'),
        ),
      ),
    ),
  ));
  await tester.pump();
  return acoes;
}

void main() {
  testWidgets('a música no palco vem grande, com quem pediu e o progresso',
      (tester) async {
    await _mostrar(tester);

    expect(find.text('NO PALCO'), findsOneWidget);
    final titulo = tester.widget<Text>(find.text('Tempo Perdido'));
    expect(titulo.style?.fontSize, greaterThanOrEqualTo(32));
    expect(find.text('Legião Urbana · pedido por Bruno'), findsOneWidget);
    expect(find.byType(ProgressoDaMusica), findsOneWidget);
    // Vidro com luz de palco.
    expect(find.byType(CartaoVidro), findsOneWidget);
    expect(find.byType(FeixesDeLuz), findsOneWidget);
  });

  testWidgets('finalizar é o botão redondo de lavanda no centro',
      (tester) async {
    final acoes = await _mostrar(tester, proxima: 'Evidências');

    final botao = find.byTooltip('Finalizar música');
    expect(botao, findsOneWidget);
    final tamanho = tester.getSize(botao);
    expect(tamanho.width, greaterThanOrEqualTo(64));
    expect(tamanho.width, tamanho.height);
    expect(find.text('Próxima: Evidências'), findsOneWidget);
    // A cifra de um lado, a escolha da cifra do outro.
    final centro = tester.getCenter(botao).dx;
    expect(
        tester.getCenter(find.byTooltip('Abrir cifra')).dx, lessThan(centro));
    expect(tester.getCenter(find.byTooltip('Escolher ou trocar cifra')).dx,
        greaterThan(centro));

    await tester.tap(botao);
    await tester.tap(find.byTooltip('Abrir cifra'));
    await tester.tap(find.byTooltip('Escolher ou trocar cifra'));
    expect(acoes, ['finalizar', 'cifra', 'escolher']);
  });

  testWidgets('sem próxima na fila, o rótulo diz o que o botão faz',
      (tester) async {
    await _mostrar(tester);

    expect(find.text('Finalizar música'), findsOneWidget);
    expect(find.textContaining('Próxima:'), findsNothing);
  });

  testWidgets('cabe em celular de 360px', (tester) async {
    await _mostrar(tester, proxima: 'Garota de Ipanema', largura: 360);

    expect(tester.takeException(), isNull);
  });
}
