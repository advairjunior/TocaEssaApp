import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../tema/tema_toca_essa.dart';
import 'capa_gerada.dart';

/// Barra fixa no rodapé: um toque abre a cifra da próxima música, para não
/// haver silêncio entre uma música e outra no palco. Depois do Tocar, mostra
/// em cima a música que começou, com Desfazer, sem cobrir a próxima.
class BarraProximaMusica extends StatelessWidget {
  const BarraProximaMusica({
    super.key,
    required this.titulo,
    required this.detalhe,
    required this.salvando,
    required this.tocar,
    this.comecou,
    this.desfazer,
  });

  /// Próxima música; nula quando não sobrou nada para tocar.
  final String? titulo;
  final String? detalhe;
  final bool salvando;
  final VoidCallback tocar;
  final String? comecou;
  final VoidCallback? desfazer;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    // Cápsula de vidro que flutua sobre a lista, longe das bordas, como a
    // navegação de baixo: translúcida e desfocada, a lista passa por trás.
    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: CoresTocaEssa.bordaVidro),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x99000000),
                      blurRadius: 28,
                      offset: Offset(0, 10)),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Material(
                    color: const Color(0xE6141418),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 10, 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (comecou != null) _comecou(texto),
                          if (titulo != null) _proxima(texto),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _comecou(TextTheme texto) => Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              size: 18, color: CoresTocaEssa.sucesso),
          const SizedBox(width: EspacoTocaEssa.pequeno),
          Expanded(
            child: Text(
              'Começou: $comecou',
              style: texto.bodyMedium
                  ?.copyWith(color: CoresTocaEssa.textoSecundario),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (desfazer != null)
            TextButton(
              onPressed: salvando ? null : desfazer,
              child: const Text('Desfazer'),
            ),
        ],
      );

  Widget _proxima(TextTheme texto) => Padding(
        padding: const EdgeInsets.only(top: EspacoTocaEssa.mini),
        child: Row(
          children: [
            CapaGerada(semente: titulo!, tamanho: 40),
            const SizedBox(width: EspacoTocaEssa.pequeno),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Próxima: $titulo',
                    style: texto.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (detalhe != null)
                    Text(
                      detalhe!,
                      style: texto.bodyMedium
                          ?.copyWith(color: CoresTocaEssa.textoSecundario),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            const SizedBox(width: EspacoTocaEssa.pequeno),
            FilledButton.icon(
              onPressed: salvando ? null : tocar,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Tocar'),
            ),
          ],
        ),
      );
}
