import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/dominio/modelos.dart';
import 'package:toca_essa_app/infraestrutura/api_toca_essa.dart';
import 'package:toca_essa_app/telas/sequencia_do_palco.dart';

ItemDoSetlist _item(String id, {bool tocada = false}) => ItemDoSetlist(
    id: id, apresentacaoId: 'show', titulo: id, tocada: tocada, ordem: 1);

GrupoPedidoMusical _pedido(String id, StatusPedidoMusical status) =>
    GrupoPedidoMusical(
      pedidoRepresentativoId: id,
      pedidoIds: [id],
      apresentacaoId: 'show',
      musica: 'pedido $id',
      status: status,
      criadoEm: DateTime(2026, 12, 18),
      quantidadePedidos: 1,
      solicitantes: const ['Ana'],
    );

SequenciaDoPalco _sequencia() => SequenciaDoPalco(
    api: ApiTocaEssa(enderecoBase: 'https://tocaessa.test'),
    apresentacaoId: 'show');

void main() {
  test('pedido aberto pela fila entra depois do que está tocando', () {
    final sequencia = _sequencia()
      ..itens = [_item('A', tocada: true), _item('B')]
      ..pedidos = [_pedido('P', StatusPedidoMusical.aguardando)]
      ..pedidoAberto = MusicaDoPalco.doPedido(
          _pedido('P', StatusPedidoMusical.aguardando),
          noAcervo: (titulo: 'Evidências', artista: 'Chitãozinho & Xororó'));

    expect(sequencia.paginasDoLeitor.map((p) => p.titulo),
        ['A', 'Evidências', 'B']);
  });

  test('pedido aberto que já começou não aparece duas vezes', () {
    final sequencia = _sequencia()
      ..itens = [_item('B')]
      ..pedidos = [_pedido('P', StatusPedidoMusical.tocandoAgora)]
      ..pedidoAberto = MusicaDoPalco.doPedido(
          _pedido('P', StatusPedidoMusical.aguardando),
          noAcervo: (titulo: 'Evidências', artista: null));

    expect(sequencia.paginasDoLeitor.map((p) => p.titulo), ['Evidências', 'B']);
  });
}
