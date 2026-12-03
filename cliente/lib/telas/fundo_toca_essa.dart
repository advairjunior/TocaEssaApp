import 'package:flutter/material.dart';

import 'componentes_vidro.dart';

/// Família visual da tela. No tema Palco Noturno todas têm o fundo noturno;
/// o palco, a porta de entrada, ganha também os feixes de luz.
enum VarianteFundoTocaEssa { palco, bastidores, atmosfera }

/// Mantida para as telas que já a informam; o fundo noturno é igual em todas.
enum IntensidadeFundoTocaEssa { imersiva, suave, cabecalho }

class FundoTocaEssa extends StatelessWidget {
  const FundoTocaEssa({
    super.key,
    required this.child,
    required this.variante,
    this.intensidade = IntensidadeFundoTocaEssa.suave,
  });

  final Widget child;
  final VarianteFundoTocaEssa variante;
  final IntensidadeFundoTocaEssa intensidade;

  @override
  Widget build(BuildContext context) => FundoNoturno(
        child: variante == VarianteFundoTocaEssa.palco
            ? Stack(
                fit: StackFit.expand,
                children: [
                  const Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 420,
                    child: Opacity(opacity: .7, child: FeixesDeLuz()),
                  ),
                  child,
                ],
              )
            : child,
      );
}
