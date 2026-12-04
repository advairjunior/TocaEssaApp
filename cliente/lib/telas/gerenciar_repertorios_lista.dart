part of 'gerenciar_repertorios.dart';

/// As três mais pedidas fora do acervo e o atalho para levar todas.
class _CartaoPedidas extends StatelessWidget {
  const _CartaoPedidas({required this.pedidas, required this.ver});

  final List<PedidaForaDoRepertorio> pedidas;
  final VoidCallback ver;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(EspacoTocaEssa.base),
      decoration: BoxDecoration(
        color: CoresTocaEssa.superficie,
        borderRadius: BorderRadius.circular(RaioTocaEssa.cartao),
        border: Border.all(color: CoresTocaEssa.borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pedidas pelo público', style: texto.titleMedium),
          Text('Ainda fora dos seus repertórios',
              style: texto.bodySmall
                  ?.copyWith(color: CoresTocaEssa.textoSecundario)),
          const SizedBox(height: EspacoTocaEssa.pequeno),
          for (final pedida in pedidas.take(3))
            Padding(
              padding: const EdgeInsets.only(top: EspacoTocaEssa.mini),
              child: Text('${pedida.musica} · ${pedida.resumo}'),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: ver,
              icon: const Icon(Icons.library_add_rounded),
              label: Text(pedidas.length == 1
                  ? 'Ver e adicionar'
                  : 'Ver as ${pedidas.length} e adicionar'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cada repertório num cartão de vidro, com as capas das primeiras músicas
/// em leque, como discos numa estante, e a contagem em mono.
class _LinhaRepertorio extends StatelessWidget {
  const _LinhaRepertorio({required this.repertorio, required this.abrir});
  final Repertorio repertorio;
  final VoidCallback abrir;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final total = repertorio.musicas.length;
    final capas = repertorio.musicas.take(3).map((m) => m.titulo).toList();
    return Semantics(
      button: true,
      child: CartaoVidro(
        aoTocar: abrir,
        child: Row(
          children: [
            _LequeDeCapas(sementes: capas),
            const SizedBox(width: EspacoTocaEssa.base),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(repertorio.nome, style: texto.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    '$total ${total == 1 ? 'música' : 'músicas'}',
                    style: TipografiaTocaEssa.numeros.copyWith(
                        fontSize: 13, color: CoresTocaEssa.textoSecundario),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: CoresTocaEssa.textoSecundario),
          ],
        ),
      ),
    );
  }
}

/// Até três capas sobrepostas; sem músicas, um disco vazio de vidro.
class _LequeDeCapas extends StatelessWidget {
  const _LequeDeCapas({required this.sementes});
  final List<String> sementes;

  static const _tamanho = 48.0;
  static const _passo = 14.0;

  @override
  Widget build(BuildContext context) {
    if (sementes.isEmpty) {
      return Container(
        width: _tamanho,
        height: _tamanho,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: CoresTocaEssa.bordaForte),
        ),
        child: const Icon(Icons.queue_music_rounded,
            size: 20, color: CoresTocaEssa.textoSecundario),
      );
    }
    return SizedBox(
      width: _tamanho + _passo * 2,
      height: _tamanho,
      child: Stack(
        children: [
          // A primeira música por cima, as outras espiando atrás.
          for (final (i, semente) in sementes.indexed.toList().reversed)
            Positioned(
              left: _passo * i,
              child: CapaGerada(semente: semente, tamanho: _tamanho),
            ),
        ],
      ),
    );
  }
}
