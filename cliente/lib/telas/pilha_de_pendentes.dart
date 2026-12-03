import 'package:flutter/material.dart';

import '../tema/tema_toca_essa.dart';

/// Pedidos pendentes como uma pilha de cartas: o do topo inteiro e, por
/// trás, até duas camadas que mostram que há mais esperando.
class PilhaDePendentes extends StatelessWidget {
  const PilhaDePendentes(
      {super.key, required this.topo, required this.naPilha});

  static const chaveDaCamada = ValueKey('camada-da-pilha');

  /// Quanto cada camada espia abaixo da anterior.
  static const _degrau = 8.0;

  final Widget topo;

  /// Quantos pedidos esperam atrás do topo.
  final int naPilha;

  @override
  Widget build(BuildContext context) {
    final camadas = naPilha.clamp(0, 2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: camadas * _degrau),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var nivel = camadas; nivel >= 1; nivel--)
                Positioned(
                  left: nivel * 10,
                  right: nivel * 10,
                  top: 0,
                  bottom: -nivel * _degrau,
                  child: _Camada(nivel: nivel),
                ),
              // O cartão é de vidro: sem este fundo, as camadas de trás
              // apareceriam através dele.
              DecoratedBox(
                decoration: BoxDecoration(
                  color: CoresTocaEssa.fundo,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: topo,
              ),
            ],
          ),
        ),
        const SizedBox(height: EspacoTocaEssa.medio),
        Text(
          [
            'deslize → aceita · ← recusa',
            if (naPilha > 0) '+$naPilha na pilha',
          ].join(' · '),
          textAlign: TextAlign.center,
          style: TipografiaTocaEssa.numeros
              .copyWith(fontSize: 11, color: CoresTocaEssa.textoSecundario),
        ),
      ],
    );
  }
}

class _Camada extends StatelessWidget {
  const _Camada({required this.nivel});

  final int nivel;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        key: PilhaDePendentes.chaveDaCamada,
        decoration: BoxDecoration(
          color: Color.lerp(
              CoresTocaEssa.superficieElevada, CoresTocaEssa.fundo, nivel * .3),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: CoresTocaEssa.bordaVidro),
        ),
      );
}
