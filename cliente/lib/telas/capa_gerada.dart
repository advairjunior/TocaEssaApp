import 'package:flutter/material.dart';

import '../tema/tema_toca_essa.dart';

const _paleta = [
  Color(0xFFBCB1F1), // lavanda
  Color(0xFFEE638A), // rosa
  Color(0xFF9485E0), // roxo
  Color(0xFF7DD3FC), // céu
  Color(0xFFFBBF24), // âmbar
  Color(0xFF4ADE80), // verde
];

/// Três cores da paleta escolhidas pelo nome da música: a mesma música tem
/// sempre a mesma capa, sem depender de imagem nem de rede.
List<Color> coresDaCapa(String semente) {
  final texto = semente.trim().toLowerCase();
  var hash = 7;
  for (final unidade in texto.codeUnits) {
    hash = (hash * 31 + unidade) & 0x7fffffff;
  }
  return [
    for (var i = 0; i < 3; i++) _paleta[(hash ~/ (i * 7 + 1)) % _paleta.length],
  ];
}

/// Capa de disco gerada: gradiente cônico com o furo do meio, para o
/// "Tocando agora" parecer um player.
class CapaGerada extends StatelessWidget {
  const CapaGerada({super.key, required this.semente, this.tamanho = 56});

  final String semente;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final cores = coresDaCapa(semente);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: tamanho,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: SweepGradient(colors: [...cores, cores.first]),
            boxShadow: [
              BoxShadow(
                  color: cores.first.withValues(alpha: .35), blurRadius: 18),
            ],
          ),
          child: Center(
            child: Container(
              width: tamanho * .26,
              height: tamanho * .26,
              decoration: BoxDecoration(
                color: CoresTocaEssa.fundo,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x33FFFFFF)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
