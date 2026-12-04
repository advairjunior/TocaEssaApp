import 'package:flutter/material.dart';

import '../tema/tema_toca_essa.dart';
import 'componentes_vidro.dart';

/// O código que o público digita, em destaque no topo do Mais: grande, em
/// mono, num cartão de vidro com luz. Um toque abre o QR e o link.
class CartaoDoCodigo extends StatelessWidget {
  const CartaoDoCodigo({super.key, required this.codigo, required this.abrir});

  final String codigo;
  final VoidCallback abrir;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: 'Código do público $codigo. Mostrar QR e link',
      onTap: abrir,
      excludeSemantics: true,
      child: CartaoVidro(
        aoTocar: abrir,
        raio: 26,
        atras: const FeixesDeLuz(),
        preenchimento: const EdgeInsets.all(EspacoTocaEssa.grande - 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CÓDIGO DO PÚBLICO',
                      style: TipografiaTocaEssa.numeros.copyWith(
                          fontSize: 11,
                          letterSpacing: 1.6,
                          color: CoresTocaEssa.textoSecundario)),
                  const SizedBox(height: EspacoTocaEssa.pequeno),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(codigo,
                        style: TipografiaTocaEssa.numeros.copyWith(
                            fontSize: 36,
                            letterSpacing: 6,
                            fontWeight: FontWeight.w500,
                            color: CoresTocaEssa.texto)),
                  ),
                  const SizedBox(height: EspacoTocaEssa.pequeno),
                  Text('Mostrar QR e link ›',
                      style: texto.labelLarge
                          ?.copyWith(color: CoresTocaEssa.roxoClaro)),
                ],
              ),
            ),
            const SizedBox(width: EspacoTocaEssa.medio),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0x14FFFFFF),
                borderRadius: BorderRadius.circular(RaioTocaEssa.campo),
                border: Border.all(color: CoresTocaEssa.bordaVidro),
              ),
              child: const Icon(Icons.qr_code_2_rounded,
                  size: 40, color: CoresTocaEssa.texto),
            ),
          ],
        ),
      ),
    );
  }
}
