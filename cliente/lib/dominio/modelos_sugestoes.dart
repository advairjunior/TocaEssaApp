part of 'modelos.dart';

/// Música do acervo do artista sugerida ao público ao digitar o pedido.
class SugestaoDePedido {
  const SugestaoDePedido({required this.titulo, this.artista});

  final String titulo;
  final String? artista;

  factory SugestaoDePedido.deJson(Map<String, dynamic> json) =>
      SugestaoDePedido(
        titulo: json['titulo'] as String,
        artista: json['artista'] as String?,
      );
}

const _quantasSugestoes = 4;

/// Músicas do acervo que combinam com o que o público digitou (título ou
/// cantor, sem acento), a partir de 2 letras. Some a que já está escrita
/// igual, com o mesmo cantor: não há o que completar.
List<SugestaoDePedido> sugestoesPara(
    String musica, String artista, List<SugestaoDePedido> acervo) {
  if (normalizarMusica(musica).length < 2) return const [];
  return acervo
      .where((sugestao) =>
          combinaComBusca(musica, [sugestao.titulo, sugestao.artista]) &&
          !_jaEscrita(sugestao, musica, artista))
      .take(_quantasSugestoes)
      .toList();
}

bool _jaEscrita(SugestaoDePedido sugestao, String musica, String artista) =>
    normalizarMusica(sugestao.titulo) == normalizarMusica(musica) &&
    normalizarMusica(sugestao.artista) == normalizarMusica(artista);
