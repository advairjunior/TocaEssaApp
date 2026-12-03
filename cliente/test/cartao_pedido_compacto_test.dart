import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/dominio/modelos.dart';
import 'package:toca_essa_app/telas/cartao_pedido_artista.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';

PedidoMusical _pedido({TipoPedido tipo = TipoPedido.musica}) => PedidoMusical(
      id: '44444444-4444-4444-4444-444444444444',
      apresentacaoId: '33333333-3333-3333-3333-333333333333',
      musica: tipo == TipoPedido.alo ? 'Alô' : 'Evidências',
      artista: tipo == TipoPedido.alo ? null : 'Chitãozinho & Xororó',
      nomeSolicitante: 'Ana',
      status: StatusPedidoMusical.aguardando,
      criadoEm: DateTime.utc(2026, 9, 10, 12),
      tipo: tipo,
      destinatarioAlo: tipo == TipoPedido.alo ? 'João' : null,
    );

Future<List<StatusPedidoMusical>> _mostrar(WidgetTester tester,
    {TipoPedido tipo = TipoPedido.musica}) async {
  final alterados = <StatusPedidoMusical>[];
  addTearDown(tester.view.reset);
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(390, 844) * 2;
  await tester.pumpWidget(MaterialApp(
    theme: TemaTocaEssa.escuro,
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          CartaoPedidoArtista(
            pedido: _pedido(tipo: tipo),
            alterar: alterados.add,
            abrirCifra: () {},
            escolherCifra: () {},
            compacto: true,
          ),
        ]),
      ),
    ),
  ));
  return alterados;
}

void main() {
  testWidgets('aceitar é ação média: vidro com aro de luz, não lavanda sólida',
      (tester) async {
    await _mostrar(tester);

    final botao = find.widgetWithText(OutlinedButton, 'Aceitar');
    expect(botao, findsOneWidget);
    final estilo = tester.widget<OutlinedButton>(botao).style;
    expect(estilo?.backgroundColor?.resolve({}),
        EstiloDeBotao.vidroComLuz.backgroundColor?.resolve({}));
    expect(
        find.descendant(of: botao, matching: find.byIcon(Icons.check_rounded)),
        findsOneWidget);
  });

  testWidgets('compacto: aceitar, cifra e mais opções numa linha só',
      (tester) async {
    await _mostrar(tester);

    double linha(Finder alvo) => tester.getCenter(alvo).dy;
    final aceitar = find.text('Aceitar');
    expect(linha(find.byTooltip('Abrir cifra')), closeTo(linha(aceitar), 2));
    expect(linha(find.byTooltip('Mais opções')), closeTo(linha(aceitar), 2));
    expect(find.text('Não conhecemos'), findsNothing);
    // Cabem três ou quatro na tela do celular, em vez de um e meio.
    expect(
        tester.getSize(find.byType(CartaoPedidoArtista)).height, lessThan(140));
  });

  testWidgets('compacto: as recusas ficam em mais opções', (tester) async {
    final alterados = await _mostrar(tester);

    await tester.tap(find.byTooltip('Mais opções'));
    await tester.pumpAndSettle();
    expect(find.text('Ainda não tocamos'), findsOneWidget);
    await tester.tap(find.text('Não conhecemos'));
    await tester.pumpAndSettle();

    expect(alterados, [StatusPedidoMusical.naoConhecemos]);
  });

  testWidgets('compacto: alô recusa com Não enviar', (tester) async {
    final alterados = await _mostrar(tester, tipo: TipoPedido.alo);

    expect(find.text('Aceitar Alô'), findsOneWidget);
    await tester.tap(find.byTooltip('Mais opções'));
    await tester.pumpAndSettle();
    expect(find.text('Ainda não tocamos'), findsNothing);
    await tester.tap(find.text('Não enviar'));
    await tester.pumpAndSettle();

    expect(alterados, [StatusPedidoMusical.naoConhecemos]);
  });
}
