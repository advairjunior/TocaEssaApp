/// Link público de um show pelo código, o mesmo do QR Code. Com [hino], o
/// roteiro do louvor abre direto nele.
String linkPublicoDoShow(String codigo, {String? hino}) =>
    '${_origem()}/#/publico/$codigo'
    '${hino == null ? '' : '?hino=${Uri.encodeQueryComponent(hino)}'}';

/// Link de uma cifra fora do louvor: abre direto nela, sem conta.
String linkDaCifra(String codigo) => '${_origem()}/#/cifra/$codigo';

/// Link de quem vai cuidar da linha da TV, sem conta (Passar o comando).
String linkDoComando(String token) => '${_origem()}/#/comando/$token';

/// Link do convite de músico para o evento da noite (precisa de conta de
/// artista para entrar).
String linkDoConvite(String codigo) => '${_origem()}/#/convite/$codigo';

/// Link curto do QR fixo do artista (plaquinha, adesivo, bio): o servidor
/// leva "/a/CODIGO" a "/#/a/CODIGO" e o QR fica pequeno.
String linkDoArtista(String codigo) => '${_origem()}/a/$codigo';

/// Endereço para abrir no navegador da TV da Letra na TV, sem o "https://"
/// e sem o "#/", para digitar no controle: o servidor leva "/tv" a "/#/tv".
String enderecoDaTv() =>
    '${_origem().replaceFirst(RegExp(r'^https?://'), '')}/tv';

// Endereço do app no navegador; fora dele (testes), o local.
String _origem() {
  final base = Uri.base;
  return base.scheme == 'http' || base.scheme == 'https'
      ? base.origin
      : 'http://localhost:5173';
}
