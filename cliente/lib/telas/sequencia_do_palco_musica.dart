part of 'sequencia_do_palco.dart';

/// Uma música que pode tocar no show: item do setlist ou pedido do público.
class MusicaDoPalco {
  MusicaDoPalco.doSetlist(ItemDoSetlist this.item)
      : pedido = null,
        noAcervo = null;

  /// Com [noAcervo], o pedido usa o título e o cantor que o artista
  /// cadastrou, e não o que o público digitou: é por eles que a cifra
  /// colada é achada e guardada.
  MusicaDoPalco.doPedido(GrupoPedidoMusical this.pedido, {this.noAcervo})
      : item = null;

  final ItemDoSetlist? item;
  final GrupoPedidoMusical? pedido;
  final ({String titulo, String? artista})? noAcervo;

  String get titulo => item?.titulo ?? noAcervo?.titulo ?? pedido!.musica;
  String? get artista => switch ((item, noAcervo)) {
        (final item?, _) => item.artista,
        (_, final acervo?) => acervo.artista,
        _ => pedido!.artista,
      };
  String? get tom => item != null ? item!.tom : pedido!.tomPreferido;
}
