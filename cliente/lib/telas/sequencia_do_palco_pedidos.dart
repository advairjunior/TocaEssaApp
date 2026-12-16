part of 'sequencia_do_palco.dart';

/// Pedidos do público vistos pela sequência do palco.
extension PedidosDaSequencia on SequenciaDoPalco {
  /// Título sem acento nem maiúscula → pedidos aguardando ou aceitos.
  Map<String, int> get pedidosNaFila {
    final mapa = <String, int>{};
    for (final g in pedidos) {
      if (g.status == StatusPedidoMusical.aguardando ||
          g.status == StatusPedidoMusical.aceito) {
        final chave = normalizarMusica(g.musica);
        mapa[chave] = (mapa[chave] ?? 0) + g.quantidadePedidos;
      }
    }
    return mapa;
  }

  /// Quantos pedidos esperam a música da setlist, mesmo pedida sem acento.
  int pedidosNaFilaDe(String titulo) =>
      pedidosNaFila[normalizarMusica(titulo)] ?? 0;

  /// O pedido como página do palco, com o nome que está no acervo: é por
  /// ele que a cifra colada é achada e guardada.
  MusicaDoPalco paginaDoPedido(GrupoPedidoMusical pedido) {
    final musica = musicaNoAcervo(acervo, pedido.musica, pedido.artista);
    return MusicaDoPalco.doPedido(pedido,
        noAcervo: musica == null
            ? null
            : (titulo: musica.titulo, artista: musica.artista));
  }

  int get tocadas => itens.where((i) => i.tocada).length;
  int get proximaIndex => itens.indexWhere((i) => !i.tocada);

  /// Pedidos marcados para tocar a seguir que continuam aceitos, em ordem.
  List<GrupoPedidoMusical> get pedidosASeguir => [
        for (final id in aSeguir)
          ...pedidos.where((p) =>
              p.pedidoRepresentativoId == id &&
              p.tipo == TipoPedido.musica &&
              p.status == StatusPedidoMusical.aceito),
      ];

  List<GrupoPedidoMusical> get pedidosNovos => pedidos
      .where((p) =>
          p.tipo == TipoPedido.musica &&
          p.status == StatusPedidoMusical.aguardando)
      .toList();

  List<GrupoPedidoMusical> get pedidosAceitos => pedidos
      .where((p) =>
          p.tipo == TipoPedido.musica && p.status == StatusPedidoMusical.aceito)
      .toList();

  List<GrupoPedidoMusical> get alosPendentes => pedidos
      .where((p) =>
          p.tipo == TipoPedido.alo &&
          (p.status == StatusPedidoMusical.aguardando ||
              p.status == StatusPedidoMusical.aceito))
      .toList();

  /// Marca o pedido para tocar a seguir, ou desmarca, já buscando a cifra.
  Future<void> alternarASeguir(GrupoPedidoMusical pedido) async {
    final id = pedido.pedidoRepresentativoId;
    _versaoLocal++;
    try {
      aSeguir = aSeguir.contains(id)
          ? await api.tirarPedidoASeguir(apresentacaoId, id)
          : await api.colocarPedidoASeguir(apresentacaoId, id);
    } finally {
      _versaoLocal++;
    }
    _avisar();
    if (aSeguir.contains(id)) {
      await atualizarCifra(paginaDoPedido(pedido));
    }
  }

  /// Páginas de pedido do leitor: o tocando agora, o pedido aberto pela fila
  /// (se ainda não estiver na sequência) e os pedidos a seguir. O aberto
  /// toma o lugar do mesmo pedido, com o nome que está no acervo.
  List<MusicaDoPalco> _paginasDePedido() {
    final tocando = tocandoAgora.map(paginaDoPedido).toList();
    final seguintes = pedidosASeguir.map(paginaDoPedido).toList();
    final aberto = pedidoAberto;
    if (aberto == null) return [...tocando, ...seguintes];
    final doShow = [...tocando, ...seguintes];
    final lugar =
        doShow.indexWhere((p) => SequenciaDoPalco.mesmaPagina(p, aberto));
    return lugar < 0
        ? [...tocando, aberto, ...seguintes]
        : (doShow..[lugar] = aberto);
  }

  List<GrupoPedidoMusical> get tocandoAgora => pedidos
      .where((p) =>
          p.tipo == TipoPedido.musica &&
          p.status == StatusPedidoMusical.tocandoAgora)
      .toList();
}

/// Cifras das músicas da sequência: consulta, situação e atualização.
extension CifrasDaSequencia on SequenciaDoPalco {
  /// Letra e cifra coladas no leitor; já valem para as próximas consultas.
  Future<void> salvarCifraEmTexto(MusicaDoPalco musica, String texto) async {
    final resultado =
        await api.salvarCifraEmTexto(musica.titulo, musica.artista, texto);
    _cifras = {
      ..._cifras,
      SequenciaDoPalco._chave(musica.titulo, musica.artista): resultado
    };
    _avisar();
    // O "Tom:" da cifra pode ter mudado o tom da música no servidor.
    await recarregar();
  }

  /// Sem cifra colada no app (o link do site é só reserva). Só conta depois
  /// de consultada, para não acusar falha de rede.
  bool estaSemCifra(MusicaDoPalco musica) {
    final resultado = cifraDe(musica);
    return resultado != null && resultado.texto == null;
  }

  List<ItemDoSetlist> get semCifra => itens
      .where((i) => !i.tocada && estaSemCifra(MusicaDoPalco.doSetlist(i)))
      .toList();

  /// Músicas que ainda vão tocar: a setlist que falta e os pedidos
  /// aguardando ou aceitos, com o nome do acervo, sem repetir a mesma
  /// música (o pedido que já está na setlist fica só nela).
  List<MusicaDoPalco> get _queVaoTocar {
    final vistas = <String>{};
    return [
      ...itens.where((i) => !i.tocada).map(MusicaDoPalco.doSetlist),
      ...[...pedidosAceitos, ...pedidosNovos].map(paginaDoPedido),
    ].where((musica) => vistas.add(normalizarMusica(musica.titulo))).toList();
  }

  /// O que falta colar antes do show, na setlist e nos pedidos.
  List<MusicaDoPalco> get faltaColar =>
      _queVaoTocar.where(estaSemCifra).toList();

  /// Cifra já consultada por quem abriu o leitor, para abrir sem esperar.
  void guardarCifra(MusicaDoPalco musica, ResultadoCifraDoArtista resultado) {
    _cifras = {
      ..._cifras,
      SequenciaDoPalco._chave(musica.titulo, musica.artista): resultado
    };
    _avisar();
  }

  Future<void> buscarCifras() async {
    // Os pedidos que vão tocar também: o aviso "sem cifra" conta com eles.
    final musicas = [
      ...itens.map(MusicaDoPalco.doSetlist),
      ..._queVaoTocar.where((musica) => musica.pedido != null),
      ...pedidosASeguir.map(paginaDoPedido),
      if (pedidoAberto case final aberto?) aberto,
    ];
    final resultados = await Future.wait(musicas.map(_consultarCifraSemErro));
    _cifras = {
      for (final (indice, musica) in musicas.indexed)
        if (resultados[indice] case final resultado?)
          SequenciaDoPalco._chave(musica.titulo, musica.artista): resultado,
    };
    _avisar();
  }

  /// Pedido novo que chegou depois de abrir: busca a cifra só dele.
  void buscarCifrasQueFaltam() {
    for (final musica in _queVaoTocar.where((m) => cifraDe(m) == null)) {
      atualizarCifra(musica);
    }
  }

  Future<void> atualizarCifra(MusicaDoPalco musica) async {
    final resultado = await _consultarCifraSemErro(musica);
    if (resultado == null) return;
    _cifras = {
      ..._cifras,
      SequenciaDoPalco._chave(musica.titulo, musica.artista): resultado
    };
    _avisar();
  }

  Future<ResultadoCifraDoArtista?> _consultarCifraSemErro(
      MusicaDoPalco musica) async {
    try {
      return await consultarCifra(musica);
    } catch (_) {
      // Sem a busca antecipada, o toque em Tocar busca a cifra na hora.
      return null;
    }
  }
}
