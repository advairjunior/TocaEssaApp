part of 'area_do_publico.dart';

String _textoSolicitantes(List<String> nomes) {
  if (nomes.isEmpty) return 'Pedido pelo público';
  if (nomes.length == 1) return 'Pedido por ${nomes.first}';
  if (nomes.length == 2) return 'Pedido por ${nomes[0]} e ${nomes[1]}';
  return 'Pedido por ${nomes[0]}, ${nomes[1]} e mais ${nomes.length - 2}';
}

/// Destaque da música que está no palco agora: um player de vidro, com a
/// capa gerada, a luz rosa e quem pediu.
class _MusicaTocandoAgora extends StatelessWidget {
  const _MusicaTocandoAgora({required this.pedido});
  final PedidoMusical pedido;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final secundario =
        texto.bodyMedium?.copyWith(color: CoresTocaEssa.textoSecundario);
    return CartaoVidro(
      raio: 26,
      atras: const FeixesDeLuz(cor: CoresTocaEssa.rosa),
      preenchimento: const EdgeInsets.all(EspacoTocaEssa.grande - 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const EqualizadorAoVivo(altura: 12),
              const SizedBox(width: EspacoTocaEssa.pequeno),
              Text('Tocando agora',
                  style: texto.labelLarge?.copyWith(color: CoresTocaEssa.rosa)),
            ],
          ),
          const SizedBox(height: EspacoTocaEssa.base),
          Row(
            children: [
              CapaGerada(semente: pedido.musica, tamanho: 72),
              const SizedBox(width: EspacoTocaEssa.base),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pedido.musica,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: texto.headlineSmall),
                    if (pedido.artista?.isNotEmpty == true)
                      Text(pedido.artista!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: secundario),
                  ],
                ),
              ),
            ],
          ),
          if (pedido.tocandoDesde case final desde?) ...[
            const SizedBox(height: EspacoTocaEssa.base),
            ProgressoDaMusica(desde: desde),
          ],
          const SizedBox(height: EspacoTocaEssa.medio),
          Text(_textoSolicitantes(pedido.solicitantes), style: secundario),
        ],
      ),
    );
  }
}

/// Uma música da fila: próxima (com posição e espera) ou já tocada
/// (com avaliação por estrelas).
class _LinhaFilaPublica extends StatelessWidget {
  const _LinhaFilaPublica({
    required this.pedido,
    required this.avaliando,
    this.posicao,
    this.meu = false,
    this.avaliar,
  });

  final PedidoMusical pedido;
  final int? posicao;
  final bool meu;
  final bool avaliando;
  final ValueChanged<int>? avaliar;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final secundario =
        texto.bodyMedium?.copyWith(color: CoresTocaEssa.textoSecundario);
    final detalhes = [
      if (pedido.artista?.isNotEmpty == true) pedido.artista!,
      if (pedido.formaParticipacao != FormaParticipacaoPedido.pedidoNormal)
        pedido.formaParticipacao.rotulo,
    ].join(' · ');
    final linha = Padding(
      padding: const EdgeInsets.fromLTRB(
        EspacoTocaEssa.base,
        EspacoTocaEssa.medio,
        EspacoTocaEssa.base,
        EspacoTocaEssa.medio,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MarcadorDePosicao(posicao: posicao),
              const SizedBox(width: EspacoTocaEssa.medio),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pedido.musica, style: texto.titleMedium),
                    if (meu)
                      Text(
                        'Seu pedido',
                        style: texto.labelMedium
                            ?.copyWith(color: CoresTocaEssa.roxoClaro),
                      ),
                    if (detalhes.isNotEmpty) Text(detalhes, style: secundario),
                    const SizedBox(height: 2),
                    Text(
                      [
                        _textoSolicitantes(pedido.solicitantes),
                        if (pedido.quantidadePedidos > 1)
                          '${pedido.quantidadePedidos} pedidos',
                      ].join(' · '),
                      style: texto.labelMedium
                          ?.copyWith(color: CoresTocaEssa.textoSecundario),
                    ),
                  ],
                ),
              ),
              if (posicao != null && posicao! > 0)
                Text('≈ ${posicao! * 3} min',
                    style: TipografiaTocaEssa.numeros.copyWith(
                        fontSize: 12, color: CoresTocaEssa.textoSecundario)),
              if (pedido.quantidadeAvaliacoes > 0)
                Text(
                  '${pedido.mediaAvaliacoes?.toStringAsFixed(1)} ★',
                  style: texto.labelLarge?.copyWith(color: CoresTocaEssa.ouro),
                ),
            ],
          ),
          if (avaliar != null)
            Padding(
              padding: const EdgeInsets.only(left: 44),
              child: Row(
                children: [
                  for (var estrela = 1; estrela <= 5; estrela++)
                    IconButton(
                      tooltip: '$estrela estrelas',
                      constraints:
                          const BoxConstraints(minWidth: 44, minHeight: 44),
                      padding: EdgeInsets.zero,
                      onPressed: avaliando ? null : () => avaliar!(estrela),
                      icon: Icon(
                        estrela <= (pedido.minhaAvaliacao ?? 0)
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: CoresTocaEssa.ouro,
                        size: 24,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
    if (!meu) return linha;
    // O seu pedido: a linha inteira com o realce de lavanda.
    return DecoratedBox(
      key: const ValueKey('meu-pedido-na-fila'),
      decoration: BoxDecoration(
        color: const Color(0x14BCB1F1),
        borderRadius: BorderRadius.circular(RaioTocaEssa.campo),
        border: Border.all(color: const Color(0x40BCB1F1)),
      ),
      child: linha,
    );
  }
}

/// A posição na fila em mono, com dois dígitos, num círculo de vidro; as já
/// tocadas levam um visto.
class _MarcadorDePosicao extends StatelessWidget {
  const _MarcadorDePosicao({required this.posicao});

  final int? posicao;

  @override
  Widget build(BuildContext context) => Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0x0AFFFFFF),
          shape: BoxShape.circle,
          border: Border.all(color: CoresTocaEssa.bordaVidro),
        ),
        child: posicao == null
            ? const Icon(Icons.check_rounded,
                size: 18, color: CoresTocaEssa.textoSecundario)
            : Text(
                posicao!.toString().padLeft(2, '0'),
                style: TipografiaTocaEssa.numeros
                    .copyWith(fontSize: 13, color: CoresTocaEssa.roxoClaro),
              ),
      );
}
