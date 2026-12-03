import 'package:flutter/material.dart';

import '../tema/tema_toca_essa.dart';

/// Abre e pausa os pedidos do show: uma pílula que diz o estado. Aberta, vidro
/// com ponto rosa; pausada, só o contorno e o texto apagado.
class ChipDePedidos extends StatelessWidget {
  const ChipDePedidos({super.key, required this.aberto, this.alternar});

  static const chaveDoPonto = ValueKey('ponto-dos-pedidos');

  final bool aberto;

  /// Nulo enquanto salva.
  final VoidCallback? alternar;

  @override
  Widget build(BuildContext context) {
    final rotulo = aberto ? 'Pedidos abertos' : 'Pedidos pausados';
    return Semantics(
      toggled: aberto,
      button: true,
      onTap: alternar,
      child: Tooltip(
        message: 'Receber pedidos',
        excludeFromSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Material(
            color: aberto ? const Color(0x14FFFFFF) : Colors.transparent,
            shape: StadiumBorder(
              side: BorderSide(
                  color: aberto
                      ? CoresTocaEssa.bordaForte
                      : CoresTocaEssa.bordaVidro),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: alternar,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (aberto) ...[
                      Container(
                        key: chaveDoPonto,
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: CoresTocaEssa.rosa,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Color(0x99EE638A), blurRadius: 8),
                          ],
                        ),
                      ),
                      const SizedBox(width: EspacoTocaEssa.pequeno),
                    ],
                    Flexible(
                      child: Text(
                        rotulo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: aberto
                                ? CoresTocaEssa.texto
                                : CoresTocaEssa.textoSecundario),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
