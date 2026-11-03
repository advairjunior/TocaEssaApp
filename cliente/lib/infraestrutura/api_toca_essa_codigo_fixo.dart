part of 'api_toca_essa.dart';

/// QR fixo do artista: o código da própria conta e o que o público vê.
mixin _ApiCodigoFixo on _ApiTocaEssaBase {
  Future<String> obterCodigoFixo() async {
    final resposta = await _cliente.get(
        Uri.parse('$_enderecoBase/api/artista/codigo-fixo'),
        headers: _cabecalhos(token: _tokenArtista));
    _validar(resposta);
    return (jsonDecode(resposta.body) as Map<String, dynamic>)['codigo']
        as String;
  }

  /// Nulo quando o código não existe.
  Future<PerfilPeloQr?> consultarPerfilPeloQr(String codigo) async {
    final resposta = await _cliente.get(Uri.parse(
        '$_enderecoBase/api/publico/artistas/${Uri.encodeComponent(codigo)}'));
    if (resposta.statusCode == 404) return null;
    _validar(resposta);
    return PerfilPeloQr.deJson(
        jsonDecode(resposta.body) as Map<String, dynamic>);
  }
}
