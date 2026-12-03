import 'dart:async';

import 'package:flutter/material.dart';

import '../dominio/modelos.dart';
import '../tema/tema_toca_essa.dart';

/// Barra fina com quanto da música tocando já foi e o tempo corrido. A
/// duração é a de uma música típica: passou dela, a barra para perto do fim
/// em vez de dizer que acabou.
class ProgressoDaMusica extends StatefulWidget {
  const ProgressoDaMusica({
    super.key,
    required this.desde,
    this.duracao = RelogioDoShow.ritmoPadrao,
    this.agora = DateTime.now,
  });

  final DateTime desde;
  final Duration duracao;
  final DateTime Function() agora;

  /// Longe do fim mesmo quando a música passa do tempo típico.
  static const limite = .95;

  @override
  State<ProgressoDaMusica> createState() => _ProgressoDaMusicaState();
}

class _ProgressoDaMusicaState extends State<ProgressoDaMusica> {
  Timer? _relogio;

  @override
  void initState() {
    super.initState();
    _relogio = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _relogio?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final corrido = widget.agora().difference(widget.desde);
    final positivo = corrido.isNegative ? Duration.zero : corrido;
    final fracao = widget.duracao.inMilliseconds == 0
        ? 0.0
        : positivo.inMilliseconds / widget.duracao.inMilliseconds;
    final segundos = positivo.inSeconds % 60;
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(RaioTocaEssa.pilula),
            child: LinearProgressIndicator(
              value: fracao.clamp(0.0, ProgressoDaMusica.limite),
              minHeight: 3,
              color: CoresTocaEssa.rosa,
              backgroundColor: CoresTocaEssa.borda,
            ),
          ),
        ),
        const SizedBox(width: EspacoTocaEssa.pequeno),
        Text(
          '${positivo.inMinutes}:${segundos.toString().padLeft(2, '0')}',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: CoresTocaEssa.textoSecundario,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
