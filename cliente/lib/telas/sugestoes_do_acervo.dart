import 'package:flutter/material.dart';

import '../dominio/modelos.dart';
import '../tema/tema_toca_essa.dart';

/// Músicas do repertório do artista que combinam com o que o público está
/// digitando: um toque completa a música e o cantor, e o pedido chega com o
/// nome que o artista cadastrou (a cifra dele abre de primeira).
class SugestoesDoAcervo extends StatelessWidget {
  const SugestoesDoAcervo({
    super.key,
    required this.musica,
    required this.artista,
    required this.acervo,
  });

  final TextEditingController musica;
  final TextEditingController artista;
  final List<SugestaoDePedido> acervo;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([musica, artista]),
        builder: (context, _) {
          final sugestoes = sugestoesPara(musica.text, artista.text, acervo);
          if (sugestoes.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: EspacoTocaEssa.medio),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NO REPERTÓRIO',
                  style: TipografiaTocaEssa.numeros.copyWith(
                      fontSize: 11,
                      letterSpacing: 1.4,
                      color: CoresTocaEssa.textoSecundario),
                ),
                const SizedBox(height: EspacoTocaEssa.pequeno),
                Wrap(
                  spacing: EspacoTocaEssa.pequeno,
                  runSpacing: EspacoTocaEssa.pequeno,
                  children: [
                    for (final sugestao in sugestoes)
                      ActionChip(
                        shape: const StadiumBorder(),
                        side: const BorderSide(color: CoresTocaEssa.bordaVidro),
                        backgroundColor: const Color(0x0AFFFFFF),
                        avatar: const Icon(Icons.music_note_rounded, size: 16),
                        label: Text(sugestao.artista == null
                            ? sugestao.titulo
                            : '${sugestao.titulo} · ${sugestao.artista}'),
                        onPressed: () => _escolher(sugestao),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      );

  void _escolher(SugestaoDePedido sugestao) {
    _preencher(musica, sugestao.titulo);
    _preencher(artista, sugestao.artista ?? '');
  }

  // Cursor no fim, para o público seguir digitando se quiser.
  static void _preencher(TextEditingController campo, String texto) =>
      campo.value = TextEditingValue(
        text: texto,
        selection: TextSelection.collapsed(offset: texto.length),
      );
}
