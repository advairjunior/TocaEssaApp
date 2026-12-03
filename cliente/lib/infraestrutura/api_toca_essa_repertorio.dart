part of 'api_toca_essa.dart';

/// Música do acervo sem tocar há mais de 90 dias; sem [ultimaVez], nunca
/// tocada no app.
typedef MusicaEsquecida = ({String musicaId, DateTime? ultimaVez});

mixin _ApiRepertorio on _ApiTocaEssaBase {
  Future<List<MusicaEsquecida>> listarMusicasEsquecidas() async {
    final resposta = await _cliente.get(
      Uri.parse('$_enderecoBase/api/artista/musicas-esquecidas'),
      headers: _cabecalhos(token: _tokenArtista),
    );
    _validar(resposta);
    return [
      for (final json in jsonDecode(resposta.body) as List<dynamic>)
        (
          musicaId: (json as Map<String, dynamic>)['musicaId'] as String,
          ultimaVez: switch (json['ultimaVez']) {
            final String data => DateTime.parse(data),
            _ => null,
          },
        ),
    ];
  }

  Future<List<Repertorio>> listarRepertorios() async {
    final resposta = await _cliente.get(
      Uri.parse('$_enderecoBase/api/artista/repertorios'),
      headers: _cabecalhos(token: _tokenArtista),
    );
    _validar(resposta);
    return (jsonDecode(resposta.body) as List<dynamic>)
        .map((r) => Repertorio.deJson(r as Map<String, dynamic>))
        .toList();
  }

  /// Pedidas em todos os shows e fora dos repertórios, as mais pedidas
  /// primeiro.
  Future<List<PedidaForaDoRepertorio>> listarPedidasForaDoRepertorio() async {
    final resposta = await _cliente.get(
      Uri.parse('$_enderecoBase/api/artista/repertorios/pedidas-fora'),
      headers: _cabecalhos(token: _tokenArtista),
    );
    _validar(resposta);
    return (jsonDecode(resposta.body) as List<dynamic>)
        .map((p) => PedidaForaDoRepertorio.deJson(p as Map<String, dynamic>))
        .toList();
  }

  Future<Repertorio> criarRepertorio(String nome) async {
    final resposta = await _cliente.post(
      Uri.parse('$_enderecoBase/api/artista/repertorios'),
      headers: _cabecalhos(token: _tokenArtista, json: true),
      body: jsonEncode({'nome': nome}),
    );
    _validar(resposta);
    return Repertorio.deJson(jsonDecode(resposta.body) as Map<String, dynamic>);
  }

  Future<Repertorio> renomearRepertorio(String id, String nome) async {
    final resposta = await _cliente.put(
      Uri.parse('$_enderecoBase/api/artista/repertorios/$id'),
      headers: _cabecalhos(token: _tokenArtista, json: true),
      body: jsonEncode({'nome': nome}),
    );
    _validar(resposta);
    return Repertorio.deJson(jsonDecode(resposta.body) as Map<String, dynamic>);
  }

  Future<void> excluirRepertorio(String id) async {
    final resposta = await _cliente.delete(
      Uri.parse('$_enderecoBase/api/artista/repertorios/$id'),
      headers: _cabecalhos(token: _tokenArtista),
    );
    _validar(resposta);
  }

  Future<MusicaDoRepertorio> adicionarMusicaAoRepertorio(
      String repertorioId, String titulo, String? artista,
      {String? tom}) async {
    final resposta = await _cliente.post(
      Uri.parse('$_enderecoBase/api/artista/repertorios/$repertorioId/musicas'),
      headers: _cabecalhos(token: _tokenArtista, json: true),
      body: jsonEncode({'titulo': titulo, 'artista': artista, 'tom': tom}),
    );
    _validar(resposta);
    return MusicaDoRepertorio.deJson(
        jsonDecode(resposta.body) as Map<String, dynamic>);
  }

  /// Várias músicas de uma vez para [repertorioId] ou para um repertório
  /// novo chamado [nomeNovo]; o servidor não repete as que já estão nele.
  Future<MusicasAdicionadas> adicionarMusicasAoRepertorio({
    String? repertorioId,
    String? nomeNovo,
    required List<MusicaParaRepertorio> musicas,
  }) async {
    final resposta = await _cliente.post(
      Uri.parse('$_enderecoBase/api/artista/repertorios/musicas'),
      headers: _cabecalhos(token: _tokenArtista, json: true),
      body: jsonEncode({
        if (repertorioId != null) 'repertorioId': repertorioId,
        if (nomeNovo != null) 'nomeNovo': nomeNovo,
        'musicas': [
          for (final musica in musicas)
            {
              'titulo': musica.titulo,
              'artista': musica.artista,
              'tom': musica.tom,
              if (musica.linkDoVideo != null) 'linkDoVideo': musica.linkDoVideo,
            },
        ],
      }),
    );
    _validar(resposta);
    return MusicasAdicionadas.deJson(
        jsonDecode(resposta.body) as Map<String, dynamic>);
  }

  /// O servidor lê a playlist do YouTube e devolve os títulos já limpos.
  Future<PlaylistLida> lerPlaylistDoYouTube(String link) async {
    final resposta = await _cliente.post(
      Uri.parse('$_enderecoBase/api/artista/repertorios/playlist'),
      headers: _cabecalhos(token: _tokenArtista, json: true),
      body: jsonEncode({'link': link}),
    );
    _validar(resposta);
    return PlaylistLida.deJson(
        jsonDecode(resposta.body) as Map<String, dynamic>);
  }

  Future<MusicaDoRepertorio> editarMusicaDoRepertorio(
      String repertorioId, String musicaId, String titulo,
      {String? artista, String? tom}) async {
    final resposta = await _cliente.put(
      Uri.parse(
          '$_enderecoBase/api/artista/repertorios/$repertorioId/musicas/$musicaId'),
      headers: _cabecalhos(token: _tokenArtista, json: true),
      body: jsonEncode({'titulo': titulo, 'artista': artista, 'tom': tom}),
    );
    _validar(resposta);
    return MusicaDoRepertorio.deJson(
        jsonDecode(resposta.body) as Map<String, dynamic>);
  }

  Future<void> removerMusicaDoRepertorio(
      String repertorioId, String musicaId) async {
    final resposta = await _cliente.delete(
      Uri.parse(
          '$_enderecoBase/api/artista/repertorios/$repertorioId/musicas/$musicaId'),
      headers: _cabecalhos(token: _tokenArtista),
    );
    _validar(resposta);
  }

  Future<Repertorio> reordenarMusicasDoRepertorio(
      String repertorioId, List<String> musicaIds) async {
    final resposta = await _cliente.put(
      Uri.parse(
          '$_enderecoBase/api/artista/repertorios/$repertorioId/musicas/ordem'),
      headers: _cabecalhos(token: _tokenArtista, json: true),
      body: jsonEncode({'musicaIds': musicaIds}),
    );
    _validar(resposta);
    return Repertorio.deJson(jsonDecode(resposta.body) as Map<String, dynamic>);
  }

  Future<List<ItemDoSetlist>> obterSetlist(String apresentacaoId) async {
    final resposta = await _cliente.get(
      Uri.parse('$_enderecoBase/api/apresentacoes/$apresentacaoId/setlist'),
      headers: _cabecalhos(token: _tokenArtista),
    );
    _validar(resposta);
    return (jsonDecode(resposta.body) as List<dynamic>)
        .map((i) => ItemDoSetlist.deJson(i as Map<String, dynamic>))
        .toList();
  }

  /// Coloca as músicas do acervo no fim da setlist; o servidor não repete
  /// as que já estão nela.
  Future<List<ItemDoSetlist>> adicionarMusicasAoSetlist(
          String apresentacaoId, List<String> musicaIds) async =>
      _lerSetlist(await _cliente.post(
        Uri.parse(
            '$_enderecoBase/api/apresentacoes/$apresentacaoId/setlist/musicas'),
        headers: _cabecalhos(token: _tokenArtista, json: true),
        body: jsonEncode({'musicaIds': musicaIds}),
      ));

  /// Música fora do acervo; com [repertorioId], fica também no acervo.
  Future<List<ItemDoSetlist>> adicionarMusicaAvulsa(
    String apresentacaoId, {
    required String titulo,
    String? artista,
    String? tom,
    String? repertorioId,
  }) async =>
      _lerSetlist(await _cliente.post(
        Uri.parse(
            '$_enderecoBase/api/apresentacoes/$apresentacaoId/setlist/avulsa'),
        headers: _cabecalhos(token: _tokenArtista, json: true),
        body: jsonEncode({
          'titulo': titulo,
          'artista': artista,
          'tom': tom,
          'repertorioId': repertorioId,
        }),
      ));

  Future<List<ItemDoSetlist>> removerItemDoSetlist(
          String apresentacaoId, String itemId) async =>
      _lerSetlist(await _cliente.delete(
        Uri.parse(
            '$_enderecoBase/api/apresentacoes/$apresentacaoId/setlist/$itemId'),
        headers: _cabecalhos(token: _tokenArtista),
      ));

  /// [itemIds] é a nova ordem das músicas que ainda não foram tocadas.
  Future<List<ItemDoSetlist>> reordenarSetlist(
          String apresentacaoId, List<String> itemIds) async =>
      _lerSetlist(await _cliente.put(
        Uri.parse(
            '$_enderecoBase/api/apresentacoes/$apresentacaoId/setlist/ordem'),
        headers: _cabecalhos(token: _tokenArtista, json: true),
        body: jsonEncode({'itemIds': itemIds}),
      ));

  List<ItemDoSetlist> _lerSetlist(http.Response resposta) {
    _validar(resposta);
    return (jsonDecode(resposta.body) as List<dynamic>)
        .map((i) => ItemDoSetlist.deJson(i as Map<String, dynamic>))
        .toList();
  }

  Future<ItemDoSetlist> marcarItemDoSetlist(
      String apresentacaoId, String itemId, bool tocada) async {
    final resposta = await _cliente.patch(
      Uri.parse(
          '$_enderecoBase/api/apresentacoes/$apresentacaoId/setlist/$itemId/tocada'),
      headers: _cabecalhos(token: _tokenArtista, json: true),
      body: jsonEncode({'tocada': tocada}),
    );
    _validar(resposta);
    return ItemDoSetlist.deJson(
        jsonDecode(resposta.body) as Map<String, dynamic>);
  }

  Future<void> limparSetlist(String apresentacaoId) async {
    final resposta = await _cliente.delete(
      Uri.parse('$_enderecoBase/api/apresentacoes/$apresentacaoId/setlist'),
      headers: _cabecalhos(token: _tokenArtista),
    );
    _validar(resposta);
  }
}
