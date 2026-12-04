import 'package:flutter/material.dart';

import '../tema/tema_toca_essa.dart';
import 'componentes_vidro.dart';
import 'saudacao_do_painel.dart';

/// "HOJE", "AMANHÃ" ou "EM 6 DIAS", contando dias de calendário.
String contagemAteOShow(DateTime data, DateTime hoje) {
  final dias = DateTime(data.year, data.month, data.day)
      .difference(DateTime(hoje.year, hoje.month, hoje.day))
      .inDays;
  return switch (dias) {
    <= 0 => 'HOJE',
    1 => 'AMANHÃ',
    _ => 'EM $dias DIAS',
  };
}

/// Um show agendado como ingresso de vidro, para o carrossel do painel: a
/// data em mono, o nome, o local e, depois do picote, quanto falta.
class IngressoDoShow extends StatelessWidget {
  const IngressoDoShow({
    super.key,
    required this.data,
    required this.hoje,
    required this.nome,
    required this.detalhe,
    required this.tocar,
    this.aviso,
  });

  static const largura = 236.0;

  final DateTime data;
  final DateTime hoje;
  final String nome;
  final String detalhe;
  final VoidCallback tocar;

  /// No lugar da contagem, em rosa: "Já passou" quando esqueceram de encerrar.
  final String? aviso;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final mono = TipografiaTocaEssa.numeros.copyWith(
        fontSize: 11, letterSpacing: 1.2, color: CoresTocaEssa.roxoClaro);
    return SizedBox(
      width: largura,
      child: Semantics(
        button: true,
        child: CartaoVidro(
          aoTocar: tocar,
          raio: 22,
          preenchimento: const EdgeInsets.all(EspacoTocaEssa.base),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(dataCurtaDoDia(data), style: mono),
              const SizedBox(height: EspacoTocaEssa.pequeno),
              Text(
                nome,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: texto.titleLarge?.copyWith(height: 1.15),
              ),
              const SizedBox(height: EspacoTocaEssa.mini),
              Text(
                detalhe,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: texto.bodySmall
                    ?.copyWith(color: CoresTocaEssa.textoSecundario),
              ),
              const SizedBox(height: EspacoTocaEssa.medio),
              const _Picote(),
              const SizedBox(height: EspacoTocaEssa.medio),
              Text(
                aviso?.toUpperCase() ?? contagemAteOShow(data, hoje),
                style: mono.copyWith(
                    color: aviso == null
                        ? CoresTocaEssa.textoSecundario
                        : CoresTocaEssa.rosa),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A linha tracejada do ingresso.
class _Picote extends StatelessWidget {
  const _Picote();

  @override
  Widget build(BuildContext context) => const SizedBox(
        height: 1,
        width: double.infinity,
        child: CustomPaint(painter: _PintorDoPicote()),
      );
}

class _PintorDoPicote extends CustomPainter {
  const _PintorDoPicote();

  @override
  void paint(Canvas canvas, Size size) {
    final tinta = Paint()
      ..color = CoresTocaEssa.bordaForte
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, 0), Offset(x + 4, 0), tinta);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
