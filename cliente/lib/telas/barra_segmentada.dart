import 'package:flutter/material.dart';

import '../tema/tema_toca_essa.dart';

/// Progresso da setlist como um placar: um traço por música, as tocadas
/// acesas em lavanda (verdes quando a lista acaba). Acima de 30 músicas os
/// traços ficariam minúsculos, então vira uma barra contínua.
class BarraSegmentada extends StatelessWidget {
  const BarraSegmentada({super.key, required this.total, required this.feitas});

  static const chaveFeito = ValueKey('segmento-feito');
  static const chaveFalta = ValueKey('segmento-falta');
  static const _maximoDeTracos = 30;

  final int total;
  final int feitas;

  @override
  Widget build(BuildContext context) {
    final completa = total > 0 && feitas >= total;
    final acesa = completa ? CoresTocaEssa.sucesso : CoresTocaEssa.roxoClaro;
    if (total == 0 || total > _maximoDeTracos) {
      return LinearProgressIndicator(
        value: total > 0 ? feitas / total : 0,
        minHeight: 6,
        color: acesa,
        borderRadius: BorderRadius.circular(RaioTocaEssa.pilula),
      );
    }
    return SizedBox(
      height: 6,
      child: Row(
        // Os traços ocupam a altura toda; sem isto, ficavam com 0.
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Expanded(
              child: DecoratedBox(
                key: i < feitas ? chaveFeito : chaveFalta,
                decoration: BoxDecoration(
                  color: i < feitas ? acesa : const Color(0x2EFFFFFF),
                  borderRadius: BorderRadius.circular(RaioTocaEssa.pilula),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
