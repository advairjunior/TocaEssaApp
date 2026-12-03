import 'package:flutter/material.dart';

import '../dominio/modelos.dart';
import '../tema/tema_toca_essa.dart';
import 'componentes_ao_vivo.dart';
import 'componentes_vidro.dart';
import 'progresso_da_musica.dart';

/// A música que está tocando, no topo do show do artista, como um player:
/// título grande, quem pediu, o progresso e, no centro, o botão redondo de
/// lavanda que finaliza a música. A cifra fica de um lado, a escolha da
/// cifra do outro.
class PalcoDoShow extends StatelessWidget {
  const PalcoDoShow({
    super.key,
    required this.grupo,
    required this.finalizar,
    this.proxima,
    this.abrirCifra,
    this.escolherCifra,
  });

  final GrupoPedidoMusical grupo;
  final VoidCallback finalizar;

  /// A primeira da fila, que costuma vir depois desta.
  final String? proxima;
  final VoidCallback? abrirCifra;
  final VoidCallback? escolherCifra;

  String get _subtitulo => [
        if (grupo.artista?.isNotEmpty == true) grupo.artista!,
        if (grupo.solicitantes.isNotEmpty)
          'pedido por ${_nomes(grupo.solicitantes)}',
      ].join(' · ');

  static String _nomes(List<String> nomes) => switch (nomes.length) {
        1 => nomes.first,
        2 => '${nomes[0]} e ${nomes[1]}',
        _ => '${nomes[0]} e mais ${nomes.length - 1}',
      };

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return CartaoVidro(
      raio: 26,
      atras: const FeixesDeLuz(cor: CoresTocaEssa.rosa),
      preenchimento: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const EqualizadorAoVivo(altura: 12),
              const SizedBox(width: EspacoTocaEssa.pequeno),
              Text(
                'NO PALCO',
                style: TipografiaTocaEssa.numeros.copyWith(
                  fontSize: 11,
                  letterSpacing: 1.6,
                  color: CoresTocaEssa.rosa,
                ),
              ),
            ],
          ),
          const SizedBox(height: EspacoTocaEssa.medio),
          Text(
            grupo.musica,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: texto.headlineMedium?.copyWith(
              fontSize: 34,
              height: 1.05,
              letterSpacing: -1.4,
            ),
          ),
          if (_subtitulo.isNotEmpty) ...[
            const SizedBox(height: EspacoTocaEssa.pequeno),
            Text(
              _subtitulo,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: texto.bodyMedium
                  ?.copyWith(color: CoresTocaEssa.textoSecundario),
            ),
          ],
          if (grupo.recado?.isNotEmpty == true) ...[
            const SizedBox(height: EspacoTocaEssa.pequeno),
            Text(
              '“${grupo.recado}”',
              style: TipografiaTocaEssa.serifa
                  .copyWith(fontSize: 18, color: CoresTocaEssa.texto),
            ),
          ],
          if (grupo.tocandoDesde case final desde?) ...[
            const SizedBox(height: EspacoTocaEssa.base),
            ProgressoDaMusica(desde: desde),
          ],
          const SizedBox(height: EspacoTocaEssa.base),
          Row(
            children: [
              _BotaoLateral(
                icone: Icons.menu_book_rounded,
                dica: 'Abrir cifra',
                tocar: abrirCifra,
              ),
              Expanded(
                child: Column(
                  children: [
                    SizedBox.square(
                      dimension: 72,
                      child: FilledButton(
                        onPressed: finalizar,
                        style: FilledButton.styleFrom(
                          shape: const CircleBorder(),
                          padding: EdgeInsets.zero,
                          minimumSize: const Size.square(72),
                          elevation: 8,
                          shadowColor:
                              CoresTocaEssa.roxoClaro.withValues(alpha: .6),
                        ),
                        child: Tooltip(
                          message: 'Finalizar música',
                          child: const SizedBox.square(
                            dimension: 72,
                            child: Icon(Icons.skip_next_rounded, size: 34),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: EspacoTocaEssa.pequeno),
                    Text(
                      proxima == null
                          ? 'Finalizar música'
                          : 'Próxima: $proxima',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: texto.labelMedium
                          ?.copyWith(color: CoresTocaEssa.textoSecundario),
                    ),
                  ],
                ),
              ),
              _BotaoLateral(
                icone: Icons.link_rounded,
                dica: 'Escolher ou trocar cifra',
                tocar: escolherCifra,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Botão redondo de contorno, dos lados do botão principal.
class _BotaoLateral extends StatelessWidget {
  const _BotaoLateral(
      {required this.icone, required this.dica, required this.tocar});

  final IconData icone;
  final String dica;
  final VoidCallback? tocar;

  @override
  Widget build(BuildContext context) => tocar == null
      ? const SizedBox(width: 52)
      : IconButton.outlined(
          tooltip: dica,
          onPressed: tocar,
          iconSize: 22,
          style: IconButton.styleFrom(
            fixedSize: const Size.square(52),
            foregroundColor: CoresTocaEssa.texto,
            side: const BorderSide(color: CoresTocaEssa.bordaForte),
            backgroundColor: const Color(0x0AFFFFFF),
          ),
          icon: Icon(icone),
        );
}
