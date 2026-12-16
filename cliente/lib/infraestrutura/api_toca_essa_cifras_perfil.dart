part of 'api_toca_essa.dart';

mixin _ApiCifrasPerfil on _ApiTocaEssaBase {
  Future<ResultadoCifraDoArtista> consultarCifra(
      String musica, String? artista) async {
    final parametros = <String, String>{
      'musica': musica,
      if (artista != null && artista.trim().isNotEmpty) 'artista': artista,
    };
    final uri = Uri.parse('$_enderecoBase/api/artista/cifras/consulta')
        .replace(queryParameters: parametros);
    final resposta = await _cliente.get(
      uri,
      headers: _cabecalhos(token: _tokenArtista),
    );
    _validar(resposta);
    return ResultadoCifraDoArtista.deJson(
        jsonDecode(resposta.body) as Map<String, dynamic>);
  }

  Future<List<CifraDoArtista>> listarCifras() async {
    final resposta = await _cliente.get(
      Uri.parse('$_enderecoBase/api/artista/cifras'),
      headers: _cabecalhos(token: _tokenArtista),
    );
    _validar(resposta);
    return (jsonDecode(resposta.body) as List<dynamic>)
        .map((item) => CifraDoArtista.deJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Para cada música do repertório: se tem cifra colada, o link e a pesquisa.
  Future<List<CifraDaMusicaDoRepertorio>> listarCifrasDoRepertorio(
      String repertorioId) async {
    final resposta = await _cliente.get(
      Uri.parse('$_enderecoBase/api/artista/repertorios/$repertorioId/cifras'),
      headers: _cabecalhos(token: _tokenArtista),
    );
    _validar(resposta);
    return (jsonDecode(resposta.body) as List<dynamic>)
        .map((item) =>
            CifraDaMusicaDoRepertorio.deJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Código do link de compartilhar a cifra colada da música.
  Future<String> obterCodigoParaCompartilharCifra(
      String musica, String? artista) async {
    final uri = Uri.parse('$_enderecoBase/api/artista/cifras/compartilhar')
        .replace(queryParameters: {
      'musica': musica,
      if (artista != null && artista.trim().isNotEmpty) 'artista': artista,
    });
    final resposta =
        await _cliente.get(uri, headers: _cabecalhos(token: _tokenArtista));
    _validar(resposta);
    return (jsonDecode(resposta.body) as Map<String, dynamic>)['codigo']
        as String;
  }

  /// Cifra aberta pelo link, sem conta.
  Future<CifraCompartilhada> obterCifraCompartilhada(String codigo) async {
    final resposta = await _cliente.get(
        Uri.parse('$_enderecoBase/api/publico/cifras/${codigo.trim()}'),
        headers: _cabecalhos());
    _validar(resposta);
    return CifraCompartilhada.deJson(
        jsonDecode(resposta.body) as Map<String, dynamic>);
  }

  /// Salva a letra e cifra coladas no app; texto vazio apaga.
  Future<ResultadoCifraDoArtista> salvarCifraEmTexto(
      String musica, String? artista, String texto) async {
    final resposta = await _cliente.put(
      Uri.parse('$_enderecoBase/api/artista/cifras/texto'),
      headers: _cabecalhos(token: _tokenArtista, json: true),
      body: jsonEncode({'musica': musica, 'artista': artista, 'texto': texto}),
    );
    _validar(resposta);
    return ResultadoCifraDoArtista.deJson(
        jsonDecode(resposta.body) as Map<String, dynamic>);
  }

  Future<CifraDoArtista> salvarCifra(
      String musica, String? artista, String url) async {
    final resposta = await _cliente.put(
      Uri.parse('$_enderecoBase/api/artista/cifras'),
      headers: _cabecalhos(token: _tokenArtista, json: true),
      body: jsonEncode({
        'musica': musica,
        'artista': artista,
        'url': url,
      }),
    );
    _validar(resposta);
    return CifraDoArtista.deJson(
        jsonDecode(resposta.body) as Map<String, dynamic>);
  }

  /// Cifras coladas que nenhuma música do artista usa mais.
  Future<List<CifraSemMusica>> listarCifrasSemMusica() async {
    final resposta = await _cliente.get(
      Uri.parse('$_enderecoBase/api/artista/cifras/sem-musica'),
      headers: _cabecalhos(token: _tokenArtista),
    );
    _validar(resposta);
    return (jsonDecode(resposta.body) as List<dynamic>)
        .map((item) => CifraSemMusica.deJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Leva a cifra para o nome da música do acervo.
  Future<void> ligarCifraAMusica(String cifraId, String musicaId) async {
    final resposta = await _cliente.put(
      Uri.parse('$_enderecoBase/api/artista/cifras/$cifraId/musica'),
      headers: _cabecalhos(token: _tokenArtista, json: true),
      body: jsonEncode({'musicaId': musicaId}),
    );
    _validar(resposta);
  }

  Future<void> removerCifra(String id) async {
    final resposta = await _cliente.delete(
      Uri.parse('$_enderecoBase/api/artista/cifras/$id'),
      headers: _cabecalhos(token: _tokenArtista),
    );
    _validar(resposta);
  }

  Future<ConfiguracaoPerfilArtistico?> obterPerfil() async {
    final resposta = await _cliente.get(
      Uri.parse('$_enderecoBase/api/perfil-artistico'),
      headers: _cabecalhos(token: _tokenArtista),
    );
    if (resposta.statusCode == 404) return null;
    _validar(resposta);
    return ConfiguracaoPerfilArtistico.deJson(
        jsonDecode(resposta.body) as Map<String, dynamic>);
  }

  Future<ConfiguracaoPerfilArtistico> salvarPerfil({
    required String nomeArtistico,
    required String bio,
    required String instagram,
    required bool exibirInstagram,
    required String whatsapp,
    required bool exibirWhatsapp,
    required bool pixAtivo,
    required String pixChave,
    required String pixNomeBeneficiario,
    required String pixCidadeBeneficiario,
    required String pixMensagem,
  }) async {
    final resposta = await _cliente.put(
      Uri.parse('$_enderecoBase/api/perfil-artistico'),
      headers: _cabecalhos(token: _tokenArtista, json: true),
      body: jsonEncode({
        'nomeArtistico': nomeArtistico,
        'bio': bio,
        'instagram': instagram,
        'exibirInstagram': exibirInstagram,
        'whatsapp': whatsapp,
        'exibirWhatsapp': exibirWhatsapp,
        'pixAtivo': pixAtivo,
        'pixChave': pixChave,
        'pixNomeBeneficiario': pixNomeBeneficiario,
        'pixCidadeBeneficiario': pixCidadeBeneficiario,
        'pixMensagem': pixMensagem,
      }),
    );
    _validar(resposta);
    return ConfiguracaoPerfilArtistico.deJson(
        jsonDecode(resposta.body) as Map<String, dynamic>);
  }

  Future<PerfilArtistico> enviarFotoPerfil(
    List<int> bytes,
    String nomeArquivo,
  ) async {
    final requisicao = http.MultipartRequest(
      'POST',
      Uri.parse('$_enderecoBase/api/perfil-artistico/foto'),
    );
    requisicao.headers.addAll(_cabecalhos(token: _tokenArtista));
    requisicao.files.add(http.MultipartFile.fromBytes(
      'foto',
      bytes,
      filename: nomeArquivo,
    ));
    final resposta =
        await http.Response.fromStream(await _cliente.send(requisicao));
    _validar(resposta);
    return PerfilArtistico.deJson(
        jsonDecode(resposta.body) as Map<String, dynamic>);
  }

  String? enderecoArquivo(String? caminho) {
    if (caminho == null || caminho.isEmpty) return null;
    final uri = Uri.parse(caminho);
    if (uri.hasScheme) return caminho;
    return Uri.parse(_enderecoBase).resolve(caminho).toString();
  }
}
