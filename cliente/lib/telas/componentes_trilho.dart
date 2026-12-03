import 'package:flutter/material.dart';

import '../tema/tema_toca_essa.dart';

class AbaDoTrilho {
  const AbaDoTrilho(this.rotulo, {this.quantidade, this.chamativa = false});

  final String rotulo;
  final int? quantidade;

  /// Quantidade em rosa quando há algo esperando (pedidos pendentes).
  final bool chamativa;
}

/// Abas num trilho em pílula, com um realce de vidro que desliza até a aba
/// escolhida, como nos controles segmentados das referências.
class TrilhoDeAbas extends StatelessWidget {
  const TrilhoDeAbas({
    super.key,
    required this.abas,
    required this.selecionada,
    required this.selecionar,
  });

  static const chaveDoRealce = ValueKey('realce-do-trilho');

  final List<AbaDoTrilho> abas;
  final int selecionada;
  final ValueChanged<int> selecionar;

  @override
  Widget build(BuildContext context) {
    final quantidade = abas.length;
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0x0AFFFFFF),
        borderRadius: BorderRadius.circular(RaioTocaEssa.pilula),
        border: Border.all(color: CoresTocaEssa.bordaVidro),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            alignment: Alignment(
                quantidade == 1 ? 0 : -1 + 2 * selecionada / (quantidade - 1),
                0),
            child: FractionallySizedBox(
              widthFactor: 1 / quantidade,
              heightFactor: 1,
              child: DecoratedBox(
                key: chaveDoRealce,
                decoration: BoxDecoration(
                  color: const Color(0x1FFFFFFF),
                  borderRadius: BorderRadius.circular(RaioTocaEssa.pilula),
                  border: Border.all(color: const Color(0x14FFFFFF)),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final (indice, aba) in abas.indexed)
                Expanded(
                    child: _Aba(aba, indice == selecionada, () {
                  selecionar(indice);
                })),
            ],
          ),
        ],
      ),
    );
  }
}

class _Aba extends StatelessWidget {
  const _Aba(this.aba, this.escolhida, this.tocar);

  final AbaDoTrilho aba;
  final bool escolhida;
  final VoidCallback tocar;

  @override
  Widget build(BuildContext context) {
    final cor = escolhida ? CoresTocaEssa.texto : CoresTocaEssa.textoSecundario;
    final quantidade = aba.quantidade;
    return Semantics(
      button: true,
      selected: escolhida,
      label: quantidade == null ? aba.rotulo : '${aba.rotulo} $quantidade',
      excludeSemantics: true,
      onTap: tocar,
      child: InkWell(
        onTap: tocar,
        borderRadius: BorderRadius.circular(RaioTocaEssa.pilula),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  aba.rotulo,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: cor,
                      fontWeight:
                          escolhida ? FontWeight.w600 : FontWeight.w500),
                ),
                if (quantidade != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    '$quantidade',
                    style: TipografiaTocaEssa.numeros.copyWith(
                      fontSize: 12,
                      color: aba.chamativa && quantidade > 0
                          ? CoresTocaEssa.rosa
                          : CoresTocaEssa.textoSecundario,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
