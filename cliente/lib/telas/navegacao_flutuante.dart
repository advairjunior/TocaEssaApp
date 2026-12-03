import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../tema/tema_toca_essa.dart';

/// A barra de navegação de baixo numa cápsula de vidro que flutua longe das
/// bordas da tela, acima da barra de gestos do iPhone.
class NavegacaoFlutuante extends StatelessWidget {
  const NavegacaoFlutuante({super.key, required this.child});

  /// A NavigationBar, que continua cuidando das abas.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(RaioTocaEssa.pilula),
            border: Border.all(color: CoresTocaEssa.bordaVidro),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x99000000),
                  blurRadius: 32,
                  offset: Offset(0, 12)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(RaioTocaEssa.pilula),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Theme(
                data: tema.copyWith(
                  navigationBarTheme: tema.navigationBarTheme.copyWith(
                    height: 64,
                    backgroundColor: const Color(0xE6141418),
                    indicatorShape: const StadiumBorder(),
                  ),
                ),
                child: MediaQuery.removePadding(
                  context: context,
                  removeBottom: true,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
