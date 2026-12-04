part of 'estatisticas_da_apresentacao.dart';

class _NumeroDaFaixa extends StatelessWidget {
  const _NumeroDaFaixa({required this.valor, required this.rotulo});

  final int valor;
  final String rotulo;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          // Placar: números grandes em mono.
          NumeroQueSobe(valor,
              estilo: TipografiaTocaEssa.numeros.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                  color: CoresTocaEssa.texto)),
          const SizedBox(height: 2),
          Text(
            rotulo,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: texto.labelMedium
                ?.copyWith(color: CoresTocaEssa.textoSecundario),
          ),
        ],
      ),
    );
  }
}

/// Música do ranking com barra proporcional à mais pedida.
class _LinhaRanking extends StatelessWidget {
  const _LinhaRanking({
    required this.posicao,
    required this.musica,
    required this.proporcao,
  });

  final int posicao;
  final MusicaMaisPedida musica;
  final double proporcao;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final quantidade = musica.quantidade;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: EspacoTocaEssa.base,
        vertical: EspacoTocaEssa.medio,
      ),
      child: Row(
        children: [
          // A mais pedida ganha a capa; as outras, a posição em mono.
          SizedBox(
            width: 40,
            child: posicao == 1
                ? CapaGerada(semente: musica.musica, tamanho: 40)
                : Text(
                    '$posicao'.padLeft(2, '0'),
                    textAlign: TextAlign.center,
                    style: TipografiaTocaEssa.numeros.copyWith(
                        fontSize: 15, color: CoresTocaEssa.textoSecundario),
                  ),
          ),
          const SizedBox(width: EspacoTocaEssa.base),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        musica.musica,
                        overflow: TextOverflow.ellipsis,
                        style: texto.titleMedium,
                      ),
                    ),
                    const SizedBox(width: EspacoTocaEssa.pequeno),
                    Text(
                      '$quantidade ${quantidade == 1 ? 'pedido' : 'pedidos'}',
                      style: texto.labelLarge
                          ?.copyWith(color: CoresTocaEssa.roxoClaro),
                    ),
                  ],
                ),
                const SizedBox(height: EspacoTocaEssa.pequeno - 2),
                LinearProgressIndicator(
                  value: proporcao.clamp(0, 1),
                  minHeight: 4,
                  borderRadius: BorderRadius.circular(RaioTocaEssa.pilula),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LinhaParticipante extends StatelessWidget {
  const _LinhaParticipante({
    required this.participante,
    required this.enderecoFoto,
  });

  final ParticipanteDaResenha participante;
  final String? enderecoFoto;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: EspacoTocaEssa.base,
        vertical: EspacoTocaEssa.medio,
      ),
      child: Row(
        children: [
          FotoPerfilArtistico(
            enderecoFoto: enderecoFoto,
            tamanho: 44,
            iconeFallback: Icons.person_rounded,
          ),
          const SizedBox(width: EspacoTocaEssa.medio),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(participante.nome, style: texto.titleMedium),
                Text(
                  '${participante.pedidos} pedidos · '
                  '${participante.pedidosTocados} tocados',
                  style: texto.bodyMedium
                      ?.copyWith(color: CoresTocaEssa.textoSecundario),
                ),
                if (participante.musicasMaisPedidas.isNotEmpty)
                  Text(
                    'Mais pedida: ${participante.musicasMaisPedidas.first.musica}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: texto.labelMedium
                        ?.copyWith(color: CoresTocaEssa.roxoClaro),
                  ),
              ],
            ),
          ),
          if (participante.mediaAvaliacoes != null)
            Text(
              '${participante.mediaAvaliacoes!.toStringAsFixed(1)} ★',
              style: texto.labelLarge?.copyWith(color: CoresTocaEssa.ouro),
            ),
        ],
      ),
    );
  }
}
