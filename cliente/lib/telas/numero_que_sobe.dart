import 'package:flutter/material.dart';

/// Número que sobe de zero até o [valor] ao aparecer, como num painel, com
/// algarismos da mesma largura para não sacudir enquanto muda. Quem pediu
/// menos movimento no aparelho vê o valor direto.
class NumeroQueSobe extends StatelessWidget {
  const NumeroQueSobe(this.valor, {super.key, this.estilo});

  final int valor;
  final TextStyle? estilo;

  static const _duracao = Duration(milliseconds: 700);

  @override
  Widget build(BuildContext context) {
    final estiloFinal = (estilo ?? DefaultTextStyle.of(context).style)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return Text('$valor', style: estiloFinal);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: valor.toDouble()),
      duration: _duracao,
      curve: Curves.easeOutCubic,
      builder: (context, atual, _) =>
          Text('${atual.round()}', style: estiloFinal),
    );
  }
}
