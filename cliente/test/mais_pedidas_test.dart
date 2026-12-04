import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/dominio/modelos.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';
import 'package:toca_essa_app/telas/mais_pedidas.dart';

var _id = 0;

PedidoMusical _pedido(
  String musica, {
  String? artista,
  StatusPedidoMusical status = StatusPedidoMusical.aguardando,
  int quantidade = 1,
  TipoPedido tipo = TipoPedido.musica,
}) =>
    PedidoMusical(
      id: '${_id++}',
      apresentacaoId: 'a',
      musica: musica,
      artista: artista,
      status: status,
      criadoEm: DateTime.utc(2026, 12, 4, 21),
      quantidadePedidos: quantidade,
      tipo: tipo,
    );

void main() {
  test('as mais pedidas somam pedidos da mesma música, das que vão tocar', () {
    final fila = [
      _pedido('Evidências', artista: 'Chitãozinho & Xororó', quantidade: 2),
      _pedido('evidências '),
      _pedido('Tempo Perdido', status: StatusPedidoMusical.tocandoAgora),
      _pedido('Asa Branca', status: StatusPedidoMusical.finalizado),
      _pedido('Garota de Ipanema', status: StatusPedidoMusical.aceito),
      _pedido('Sozinho', status: StatusPedidoMusical.naoConhecemos),
      _pedido('', tipo: TipoPedido.alo),
    ];

    final mais = maisPedidasDaNoite(fila);

    expect(mais.map((item) => (item.musica, item.vezes)),
        [('Evidências', 3), ('Garota de Ipanema', 1)]);
    expect(mais.first.artista, 'Chitãozinho & Xororó');
  });

  test('no máximo quatro', () {
    final fila = [for (var i = 0; i < 6; i++) _pedido('Música $i')];
    expect(maisPedidasDaNoite(fila), hasLength(4));
  });

  testWidgets('chips com a contagem; tocar escolhe a música', (tester) async {
    final escolhidas = <MaisPedida>[];
    await tester.pumpWidget(MaterialApp(
      theme: TemaTocaEssa.escuro,
      home: Scaffold(
        body: ChipsMaisPedidas(
          fila: [_pedido('Evidências', quantidade: 3), _pedido('Sozinho')],
          escolher: escolhidas.add,
        ),
      ),
    ));

    expect(find.text('MAIS PEDIDAS HOJE'), findsOneWidget);
    expect(find.text('Evidências ×3'), findsOneWidget);
    expect(find.text('Sozinho'), findsOneWidget);

    await tester.tap(find.text('Evidências ×3'));
    expect(escolhidas.single.musica, 'Evidências');
  });

  testWidgets('sem pedidos na fila, nada aparece', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ChipsMaisPedidas(fila: const [], escolher: (_) {})),
    ));

    expect(find.text('MAIS PEDIDAS HOJE'), findsNothing);
  });
}
