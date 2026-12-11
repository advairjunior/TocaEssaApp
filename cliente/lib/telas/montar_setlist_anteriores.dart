part of 'montar_setlist.dart';

// Chip dos shows anteriores: fica no lugar do id de um repertório.
const _idDosAnteriores = '__shows_anteriores__';

/// Os eventos que já passaram (encerrados ou de antes de hoje), do mesmo
/// jeito que este: louvor com louvor, show com show e nunca karaokê. O mais
/// novo vem antes.
List<Apresentacao> showsAnteriores(List<Apresentacao> todas, String atualId,
    {DateTime? hoje}) {
  final atual = todas.where((a) => a.id == atualId).firstOrNull;
  if (atual == null) return const [];
  final agora = hoje ?? DateTime.now();
  final comecoDeHoje = DateTime(agora.year, agora.month, agora.day);
  return todas
      .where((a) =>
          a.id != atualId &&
          _mesmoJeito(a.tipo, atual.tipo) &&
          (a.status == StatusApresentacao.encerrada ||
              a.data.isBefore(comecoDeHoje)))
      .toList()
    ..sort((a, b) => b.data.compareTo(a.data));
}

bool _mesmoJeito(TipoApresentacao um, TipoApresentacao outro) =>
    um != TipoApresentacao.karaoke &&
    outro != TipoApresentacao.karaoke &&
    (um == TipoApresentacao.louvor) == (outro == TipoApresentacao.louvor);

String _nomeDoEvento(Apresentacao evento) =>
    '${evento.nome} · ${evento.data.day.toString().padLeft(2, '0')}/'
    '${evento.data.month.toString().padLeft(2, '0')}';

extension _ShowsAnteriores on _MontarSetlistState {
  bool get _vendoAnteriores => _repertorioId == _idDosAnteriores;

  Future<void> _carregarAnteriores() async {
    try {
      final anteriores = showsAnteriores(
          await widget.api.listarApresentacoes(), widget.apresentacaoId);
      if (mounted) _atualizar(() => _anteriores = anteriores);
    } catch (_) {
      // Sem a lista, o Montar continua com os repertórios.
    }
  }

  /// Volta ao show que estava aberto; na primeira vez, abre o último.
  void _mostrarAnteriores() {
    final aberto = _anteriorId;
    if (aberto == null) {
      _abrirAnterior(_anteriores.first.id);
    } else {
      _atualizar(() => _repertorioId = _idDosAnteriores);
    }
  }

  /// Abre a setlist do show escolhido já toda marcada; as marcadas do show
  /// que estava aberto saem.
  Future<void> _abrirAnterior(String id) async {
    try {
      final itens = _setlistsAnteriores[id] ??
          ([...await widget.api.obterSetlist(id)]
            ..sort((a, b) => a.ordem.compareTo(b.ordem)));
      if (!mounted) return;
      _atualizar(() {
        final antes = {for (final m in _anterioresNoAcervo()) m.$1.id};
        _selecionadas.removeWhere((m) => antes.contains(m.id));
        _setlistsAnteriores[id] = itens;
        _anteriorId = id;
        _repertorioId = _idDosAnteriores;
        _selecionadas.addAll([
          for (final (musica, _) in _anterioresNoAcervo())
            if (!_estaNaSetlist(musica) && !_selecionada(musica)) musica,
        ]);
      });
    } catch (erro) {
      if (mounted) mostrarErro(context, erro);
    }
  }

  List<ItemDoSetlist> get _itensDoAnterior =>
      _setlistsAnteriores[_anteriorId] ?? const [];

  MusicaDoRepertorio? _musicaDoAcervo(ItemDoSetlist item) => [
        for (final repertorio in _repertorios ?? const <Repertorio>[])
          ...repertorio.musicas,
      ]
          .where((musica) => mesmaMusica(
              musica.titulo, musica.artista, item.titulo, item.artista))
          .firstOrNull;

  List<(MusicaDoRepertorio, String?)> _anterioresNoAcervo() => [
        for (final item in _itensDoAnterior)
          if (_musicaDoAcervo(item) case final musica?) (musica, null),
      ];

  /// Qual show anterior está aberto, com a lista para trocar.
  Widget _seletorDoAnterior() {
    final aberto = _anteriores.where((a) => a.id == _anteriorId).firstOrNull;
    return Align(
      alignment: Alignment.centerLeft,
      child: PopupMenuButton<String>(
        tooltip: 'Escolher o show',
        onSelected: _abrirAnterior,
        itemBuilder: (_) => [
          for (final evento in _anteriores)
            PopupMenuItem(value: evento.id, child: Text(_nomeDoEvento(evento))),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: EspacoTocaEssa.pequeno),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(aberto == null ? '' : _nomeDoEvento(aberto)),
            const Icon(Icons.arrow_drop_down_rounded),
          ]),
        ),
      ),
    );
  }

  bool _itemNaSetlist(ItemDoSetlist item) =>
      _naSetlist.any((naSetlist) => mesmaMusica(
          naSetlist.titulo, naSetlist.artista, item.titulo, item.artista));

  Future<void> _adicionarItemAvulso(ItemDoSetlist item) async {
    try {
      final setlist = await widget.api.adicionarMusicaAvulsa(
          widget.apresentacaoId,
          titulo: item.titulo,
          artista: item.artista,
          tom: item.tom);
      if (!mounted) return;
      _atualizar(() {
        _naSetlist = setlist;
        _mudou = true;
      });
    } catch (erro) {
      if (mounted) mostrarErro(context, erro);
    }
  }

  /// As do show anterior que não estão no acervo: entram como avulsas.
  List<Widget> _linhasDosAnterioresFora() => [
        for (final item in _itensDoAnterior)
          if (_musicaDoAcervo(item) == null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(item.titulo),
              subtitle: Text(
                _itemNaSetlist(item) ? 'na ${_v.setlist}' : 'fora do acervo',
                style: TextStyle(
                    color: _itemNaSetlist(item)
                        ? CoresTocaEssa.sucesso
                        : CoresTocaEssa.textoSecundario),
              ),
              trailing: _itemNaSetlist(item)
                  ? null
                  : TextButton(
                      onPressed: () => _adicionarItemAvulso(item),
                      child: const Text('Adicionar')),
            ),
      ];
}
