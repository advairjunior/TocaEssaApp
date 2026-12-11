part of 'montar_setlist.dart';

// Chip das pedidas: fica no lugar do id de um repertório.
const _idDasPedidas = '__pedidas_para_este_show__';

/// O que o público já pediu para este show (pelo QR fixo, antes de
/// começar): só música, sem cancelados nem recusados, mais pedidas primeiro.
List<PedidoMusical> pedidasParaOShow(List<PedidoMusical> pedidos) => pedidos
    .where((pedido) =>
        pedido.tipo == TipoPedido.musica &&
        !const {
          StatusPedidoMusical.canceladoPeloPublico,
          StatusPedidoMusical.naoConhecemos,
          StatusPedidoMusical.aindaNaoSabemosTocar,
        }.contains(pedido.status))
    .toList()
  ..sort((a, b) => b.quantidadePedidos.compareTo(a.quantidadePedidos));

String _quantosPedidos(PedidoMusical pedido) => pedido.quantidadePedidos == 1
    ? '1 pedido'
    : '${pedido.quantidadePedidos} pedidos';

extension _PedidasDoShow on _MontarSetlistState {
  bool get _vendoPedidas => _repertorioId == _idDasPedidas;

  /// Com pedidas, o Montar abre nelas.
  Future<void> _carregarPedidas() async {
    try {
      final pedidas = pedidasParaOShow(
          await widget.api.listarPedidosDoArtista(widget.apresentacaoId));
      if (!mounted || pedidas.isEmpty) return;
      _atualizar(() {
        _pedidas = pedidas;
        _repertorioId = _idDasPedidas;
      });
    } catch (_) {
      // Sem os pedidos, o Montar continua com os repertórios.
    }
  }

  MusicaDoRepertorio? _noAcervo(PedidoMusical pedido) => [
        for (final repertorio in _repertorios ?? const <Repertorio>[])
          ...repertorio.musicas,
      ]
          .where((musica) => mesmaMusica(
              musica.titulo, musica.artista, pedido.musica, pedido.artista))
          .firstOrNull;

  /// As pedidas que estão no acervo, para marcar como qualquer música.
  List<(MusicaDoRepertorio, String?)> _pedidasNoAcervo() => [
        for (final pedido in _pedidas)
          if (_noAcervo(pedido) case final musica?)
            (musica, _quantosPedidos(pedido)),
      ];

  List<PedidoMusical> _pedidasForaDoAcervo() => [
        for (final pedido in _pedidas)
          if (_noAcervo(pedido) == null) pedido
      ];

  bool _pedidaNaSetlist(PedidoMusical pedido) => _naSetlist.any((item) =>
      mesmaMusica(item.titulo, item.artista, pedido.musica, pedido.artista));

  Future<void> _adicionarPedidaAvulsa(PedidoMusical pedido) async {
    try {
      final setlist = await widget.api.adicionarMusicaAvulsa(
          widget.apresentacaoId,
          titulo: pedido.musica,
          artista: pedido.artista);
      if (!mounted) return;
      _atualizar(() {
        _naSetlist = setlist;
        _mudou = true;
      });
    } catch (erro) {
      if (mounted) mostrarErro(context, erro);
    }
  }

  /// Chips do acervo: as pedidas e as esquecidas (se houver) e os
  /// repertórios.
  Widget _chipsDoAcervo(List<Repertorio> repertorios) {
    final esquecidas = _esquecidasNoAcervo().length;
    Widget chip(String id, String rotulo) => Padding(
          padding: const EdgeInsets.only(right: EspacoTocaEssa.pequeno),
          child: ChoiceChip(
            label: Text(rotulo),
            selected: id == _repertorioId,
            onSelected: (_) => _atualizar(() => _repertorioId = id),
          ),
        );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        if (_pedidas.isNotEmpty)
          chip(_idDasPedidas, 'Pedidas para este show (${_pedidas.length})'),
        if (esquecidas > 0) chip(_idDasEsquecidas, 'Esquecidas ($esquecidas)'),
        if (_anteriores.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(right: EspacoTocaEssa.pequeno),
            child: ChoiceChip(
              label: Text(_v.eventosAnteriores),
              selected: _vendoAnteriores,
              onSelected: (_) => _mostrarAnteriores(),
            ),
          ),
        for (final repertorio in repertorios)
          chip(repertorio.id, repertorio.nome),
      ]),
    );
  }

  List<Widget> _linhasDasPedidasFora() => [
        for (final pedido in _pedidasForaDoAcervo())
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(pedido.musica),
            subtitle: Text(
              _pedidaNaSetlist(pedido)
                  ? 'na ${_v.setlist}'
                  : '${_quantosPedidos(pedido)} · fora do acervo',
              style: TextStyle(
                  color: _pedidaNaSetlist(pedido)
                      ? CoresTocaEssa.sucesso
                      : CoresTocaEssa.textoSecundario),
            ),
            trailing: _pedidaNaSetlist(pedido)
                ? null
                : TextButton(
                    onPressed: () => _adicionarPedidaAvulsa(pedido),
                    child: const Text('Adicionar')),
          ),
      ];
}
