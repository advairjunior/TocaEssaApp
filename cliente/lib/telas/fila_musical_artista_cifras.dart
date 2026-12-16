part of 'fila_musical_artista.dart';

/// Cifra dos pedidos: a colada no app abre no leitor, com Tocar; o link
/// salvo abre no site; sem nenhuma das duas, dá para colar ali mesmo.
extension _CifrasDaFila on _FilaMusicalArtistaState {
  /// O pedido como página do palco, com o nome do acervo se estiver nele:
  /// é por esse nome que a cifra colada é achada e guardada.
  MusicaDoPalco _paginaDo(GrupoPedidoMusical pedido) {
    final musica = _musicaNoAcervo(pedido);
    return MusicaDoPalco.doPedido(pedido,
        noAcervo: musica == null
            ? null
            : (titulo: musica.titulo, artista: musica.artista));
  }

  Future<ResultadoCifraDoArtista> _consultarCifra(
      GrupoPedidoMusical pedido) async {
    final pagina = _paginaDo(pedido);
    final resultado =
        await widget.api.consultarCifra(pagina.titulo, pagina.artista);
    _guardarCifra(pedido, resultado);
    return resultado;
  }

  void _guardarCifra(
          GrupoPedidoMusical pedido, ResultadoCifraDoArtista resultado) =>
      _trocarCifras({..._cifras, pedido.pedidoRepresentativoId: resultado});

  /// Busca, uma vez cada, a cifra dos pedidos que ainda vão tocar. Espera o
  /// acervo, para buscar pelo nome cadastrado.
  Future<void> _buscarCifrasDosPedidos() async {
    if (!_acervoLido) return;
    final faltam = [..._tocando, ..._fila, ..._aguardando]
        .where((pedido) =>
            !_cifras.containsKey(pedido.pedidoRepresentativoId) &&
            _cifrasABuscar.add(pedido.pedidoRepresentativoId))
        .toList();
    await Future.wait(faltam.map(_buscarSemErro));
  }

  Future<void> _buscarSemErro(GrupoPedidoMusical pedido) async {
    try {
      await _consultarCifra(pedido);
    } catch (_) {
      // Sem a busca antecipada, o toque em Abrir cifra busca na hora.
    } finally {
      _cifrasABuscar.remove(pedido.pedidoRepresentativoId);
    }
  }

  /// Ação do selo "Sem cifra": nem cifra colada nem link. Nula enquanto a
  /// busca não volta, para não acusar falta por causa da rede.
  VoidCallback? _semCifra(GrupoPedidoMusical pedido) =>
      switch (_cifras[pedido.pedidoRepresentativoId]) {
        ResultadoCifraDoArtista(texto: null, cifra: null) => () =>
            _escolherCifra(pedido),
        _ => null,
      };

  /// Cifra já buscada abre direto no toque; senão busca na hora, com a aba
  /// do site já aberta para o Safari aceitar.
  Future<void> _abrirCifra(GrupoPedidoMusical pedido) async {
    final preBuscada = _cifras[pedido.pedidoRepresentativoId];
    if (preBuscada != null && preBuscada.texto != null) {
      return _abrirLeitor(pedido, preBuscada);
    }
    if (preBuscada?.cifra?.url case final url?) return _abrirLink(url);
    await _consultarEAbrir(pedido);
  }

  Future<void> _abrirLink(String url) async {
    try {
      await widget.abrirUrl(Uri.parse(url));
    } catch (erro) {
      if (mounted) mostrarErro(context, erro);
    }
  }

  Future<void> _consultarEAbrir(GrupoPedidoMusical pedido) async {
    FinalizarAberturaExterna? finalizarAbertura;
    try {
      finalizarAbertura = widget.prepararAbertura();
      final resultado = await _consultarCifra(pedido);
      final link = _linkDoSite(resultado);
      await finalizarAbertura(mounted ? link : null);
      if (link == null && mounted) await _semLinkDoSite(pedido, resultado);
    } catch (erro) {
      await finalizarAbertura?.call(null);
      if (mounted) mostrarErro(context, erro);
    }
  }

  /// O site só abre quando não há cifra colada, que vem primeiro.
  static Uri? _linkDoSite(ResultadoCifraDoArtista resultado) =>
      switch ((resultado.texto, resultado.cifra)) {
        (null, final cifra?) => Uri.parse(cifra.url),
        _ => null,
      };

  Future<void> _semLinkDoSite(
          GrupoPedidoMusical pedido, ResultadoCifraDoArtista resultado) =>
      resultado.texto != null
          ? _abrirLeitor(pedido, resultado)
          : _mostrarEscolhaDaCifra(pedido, resultado);

  Future<void> _escolherCifra(GrupoPedidoMusical pedido) async {
    try {
      final resultado = await _consultarCifra(pedido);
      if (mounted) await _mostrarEscolhaDaCifra(pedido, resultado);
    } catch (erro) {
      if (mounted) mostrarErro(context, erro);
    }
  }

  /// Leitor do show aberto no pedido, mesmo fora da sequência: as setas
  /// seguem o show e Tocar já começa o pedido. Show encerrado abre como
  /// ensaio, sem Tocar.
  Future<void> _abrirLeitor(
      GrupoPedidoMusical pedido, ResultadoCifraDoArtista resultado) async {
    final (sequencia, pagina) = _sequenciaDoLeitor(_paginaDo(pedido));
    sequencia.guardarCifra(pagina, resultado);
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => LeitorDeCifras(
        sequencia: sequencia,
        musicaInicial: pagina,
        abrirUrl: widget.abrirUrl,
      ),
    ));
    sequencia.dispose();
    if (!mounted) return;
    // No leitor a cifra pode ter sido corrigida e o pedido, começado.
    _trocarCifras({..._cifras}..remove(pedido.pedidoRepresentativoId));
    await _carregar();
  }

  (SequenciaDoPalco, MusicaDoPalco) _sequenciaDoLeitor(MusicaDoPalco pagina) {
    if (widget.apresentacao.status == StatusApresentacao.encerrada) {
      final ensaio = SequenciaDoEnsaio(api: widget.api, musicas: [
        MusicaDoRepertorio(
          id: pagina.pedido!.pedidoRepresentativoId,
          repertorioId: '',
          titulo: pagina.titulo,
          artista: pagina.artista,
          ordem: 1,
        ),
      ]);
      return (ensaio, MusicaDoPalco.doSetlist(ensaio.itens.single));
    }
    final sequencia = SequenciaDoPalco(
      api: widget.api,
      apresentacaoId: widget.apresentacao.id,
      codigo: widget.apresentacao.codigo,
    )..pedidoAberto = pagina;
    // A setlist e os pedidos chegam depois; a página do pedido já abre.
    unawaited(sequencia.carregar().catchError((Object _) {}));
    return (sequencia, pagina);
  }

  Future<void> _mostrarEscolhaDaCifra(
      GrupoPedidoMusical pedido, ResultadoCifraDoArtista resultado) async {
    final pagina = _paginaDo(pedido);
    final decisao = await mostrarEscolhaDeCifra(
      context,
      musica: pagina.titulo,
      artista: pagina.artista,
      resultado: resultado,
      abrirUrl: widget.abrirUrl,
      colarCifra: true,
    );
    if (decisao == null || !mounted) return;
    try {
      switch (decisao.tipo) {
        case TipoDecisaoCifra.colar:
          await _colarCifra(pedido, pagina, resultado.texto);
        case TipoDecisaoCifra.remover:
          final cifra = resultado.cifra;
          if (cifra == null) return;
          await widget.api.removerCifra(cifra.id);
          await _consultarCifra(pedido);
          _avisar('Link da cifra removido.');
        case TipoDecisaoCifra.salvar:
          await widget.api
              .salvarCifra(pagina.titulo, pagina.artista, decisao.url!);
          await _consultarCifra(pedido);
          _avisar('Cifra salva para os próximos pedidos.');
      }
    } catch (erro) {
      if (mounted) mostrarErro(context, erro);
    }
  }

  /// Cola a cifra no app pelo nome do acervo: vale também na setlist e nos
  /// próximos shows.
  Future<void> _colarCifra(GrupoPedidoMusical pedido, MusicaDoPalco pagina,
      String? textoAtual) async {
    final texto = await pedirCifraEmTexto(context,
        titulo: pagina.titulo, texto: textoAtual);
    if (texto == null || !mounted) return;
    final salva = await widget.api
        .salvarCifraEmTexto(pagina.titulo, pagina.artista, texto);
    _guardarCifra(pedido, salva);
    _avisar('Cifra colada: abre no leitor, aqui e na setlist.');
  }

  void _avisar(String mensagem) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }
}
