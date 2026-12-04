part of 'area_do_publico.dart';

extension _ConstrucaoAbaPedir on _AreaDoPublicoState {
  List<Widget> _construirAbaPedir(
    Apresentacao apresentacao,
    BuildContext context,
  ) =>
      [
        const SizedBox(height: 16),
        // O que está no palco agora, antes do pedido: toca e vai para a fila.
        FutureBuilder<List<PedidoMusical>>(
          future: _fila,
          builder: (context, fila) {
            final tocando = fila.data?.where(
                (item) => item.status == StatusPedidoMusical.tocandoAgora);
            if (tocando == null || tocando.isEmpty) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: EspacoTocaEssa.grande),
              child: _FaixaTocandoAgora(
                pedido: tocando.first,
                abrirFila: () => _mudarEstado(() => _abaSelecionada = 1),
              ),
            );
          },
        ),
        if (apresentacao.pedidosAbertos &&
            (apresentacao.tipo == TipoApresentacao.publica ||
                _perfilPublico != null))
          _construirFormularioPedido(apresentacao, context)
        else if (!apresentacao.pedidosAbertos)
          const _AvisoPedidosEncerrados(),
        if (_meusPedidos.isNotEmpty) ...[
          const SizedBox(height: EspacoTocaEssa.enorme + 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Seus pedidos',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              _ContadorPedidos(quantidade: _meusPedidos.length),
            ],
          ),
          const SizedBox(height: EspacoTocaEssa.medio),
          GrupoDeLinhas(
            linhas: [
              for (final pedido in _pedidosExibidos)
                _LinhaMeuPedido(
                  pedido: pedido,
                  cancelando: _pedidoSendoCancelado == pedido.id,
                  cancelar: _pedidoSendoCancelado == null &&
                          pedido.status == StatusPedidoMusical.aguardando
                      ? () => _cancelarPedido(pedido)
                      : null,
                ),
            ],
          ),
          if (_meusPedidos.length > 2)
            Align(
              alignment: Alignment.center,
              child: TextButton.icon(
                onPressed: () => _mudarEstado(
                  () => _mostrarTodosPedidos = !_mostrarTodosPedidos,
                ),
                icon: Icon(
                  _mostrarTodosPedidos
                      ? Icons.expand_less_rounded
                      : Icons.history_rounded,
                ),
                label: Text(
                  _mostrarTodosPedidos
                      ? 'Mostrar somente os recentes'
                      : 'Ver todos os ${_meusPedidos.length} pedidos',
                ),
              ),
            ),
        ],
        // Stories do evento desde antes do show; o servidor fecha 24 h após
        // o fim. No fim: o pedido é o principal.
        const SizedBox(height: EspacoTocaEssa.enorme),
        StoriesDoShow(
          api: _api,
          codigo: apresentacao.codigo,
          nome: _perfilPublico?.nome ?? _nome.text,
        ),
      ];
}

/// Faixa compacta da música no palco, no topo da aba Pedir.
class _FaixaTocandoAgora extends StatelessWidget {
  const _FaixaTocandoAgora({required this.pedido, required this.abrirFila});

  final PedidoMusical pedido;
  final VoidCallback abrirFila;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return CartaoVidro(
      aoTocar: abrirFila,
      atras: const FeixesDeLuz(cor: CoresTocaEssa.rosa),
      preenchimento: const EdgeInsets.fromLTRB(EspacoTocaEssa.base + 2,
          EspacoTocaEssa.base, EspacoTocaEssa.base, EspacoTocaEssa.base + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const EqualizadorAoVivo(altura: 14),
              const SizedBox(width: EspacoTocaEssa.pequeno),
              Text('Tocando agora',
                  style:
                      texto.labelMedium?.copyWith(color: CoresTocaEssa.rosa)),
              const Spacer(),
              const Icon(Icons.chevron_right_rounded,
                  size: 20, color: CoresTocaEssa.textoSecundario),
            ],
          ),
          const SizedBox(height: EspacoTocaEssa.medio),
          Row(
            children: [
              CapaGerada(semente: pedido.musica),
              const SizedBox(width: EspacoTocaEssa.medio),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pedido.musica,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: texto.titleLarge),
                    if (pedido.artista?.isNotEmpty == true)
                      Text(pedido.artista!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: texto.bodySmall
                              ?.copyWith(color: CoresTocaEssa.textoSecundario)),
                  ],
                ),
              ),
            ],
          ),
          if (pedido.tocandoDesde case final desde?) ...[
            const SizedBox(height: EspacoTocaEssa.pequeno),
            ProgressoDaMusica(desde: desde),
          ],
        ],
      ),
    );
  }
}

class _ContadorPedidos extends StatelessWidget {
  const _ContadorPedidos({required this.quantidade});

  final int quantidade;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: CoresTocaEssa.roxo.withValues(alpha: .18),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          '$quantidade',
          style: const TextStyle(
            color: CoresTocaEssa.roxoClaro,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}
