part of 'api_toca_essa.dart';

/// Avisos no celular: a chave do servidor, a inscrição do artista (pedidos
/// novos) e a de quem pediu (quando o pedido começar a tocar).
mixin _ApiAvisos on _ApiTocaEssaBase {
  Future<String> obterChaveDosAvisos() async {
    final resposta =
        await _cliente.get(Uri.parse('$_enderecoBase/api/publico/avisos/chave'));
    _validar(resposta);
    return (jsonDecode(resposta.body) as Map<String, dynamic>)['chave']
        as String;
  }

  Future<void> inscreverArtistaNosAvisos(InscricaoNoCelular inscricao) async {
    final resposta = await _cliente.put(
        Uri.parse('$_enderecoBase/api/artista/avisos'),
        headers: _cabecalhos(token: _tokenArtista, json: true),
        body: jsonEncode(inscricao.paraJson()));
    _validar(resposta);
  }

  Future<void> cancelarAvisosDoArtista(String endereco) async {
    final resposta = await _cliente.delete(
        Uri.parse('$_enderecoBase/api/artista/avisos')
            .replace(queryParameters: {'endereco': endereco}),
        headers: _cabecalhos(token: _tokenArtista));
    _validar(resposta);
  }

  Future<void> pedirAvisoQuandoTocar(
      String pedidoId, InscricaoNoCelular inscricao) async {
    final resposta = await _cliente.post(
        Uri.parse('$_enderecoBase/api/publico/pedidos/$pedidoId/avisos'),
        headers: _cabecalhos(json: true),
        body: jsonEncode(inscricao.paraJson()));
    _validar(resposta);
  }
}
