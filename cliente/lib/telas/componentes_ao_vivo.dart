import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema/tema_toca_essa.dart';

// O que está ao vivo "respira": um pulso curto a cada poucos segundos, em
// vez de animação sem fim (que gasta bateria no palco). Quem pediu menos
// movimento no aparelho vê tudo parado.

const _intervaloEntrePulsos = Duration(seconds: 3);

mixin _Pulsante<T extends StatefulWidget>
    on State<T>, SingleTickerProviderStateMixin<T> {
  Duration get duracaoDoPulso;

  late final controlador =
      AnimationController(vsync: this, duration: duracaoDoPulso);
  Timer? _proximos;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _proximos?.cancel();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      controlador.value = 0;
      return;
    }
    _pulsar();
    _proximos = Timer.periodic(_intervaloEntrePulsos, (_) => _pulsar());
  }

  void _pulsar() {
    if (mounted) controlador.forward(from: 0);
  }

  @override
  void dispose() {
    _proximos?.cancel();
    controlador.dispose();
    super.dispose();
  }
}

/// Ponto rosa do "ao vivo", com um halo que se abre e some.
class PontoAoVivo extends StatefulWidget {
  const PontoAoVivo({super.key, this.tamanho = 8});

  final double tamanho;

  @override
  State<PontoAoVivo> createState() => _PontoAoVivoState();
}

class _PontoAoVivoState extends State<PontoAoVivo>
    with SingleTickerProviderStateMixin, _Pulsante {
  @override
  Duration get duracaoDoPulso => const Duration(milliseconds: 1200);

  @override
  Widget build(BuildContext context) {
    final lado = widget.tamanho * 2.4;
    // Ocupa só o ponto: o halo vaza por cima, sem afastar o texto ao lado.
    return SizedBox.square(
      dimension: widget.tamanho,
      child: AnimatedBuilder(
        animation: controlador,
        builder: (context, _) {
          final t = Curves.easeOut.transform(controlador.value);
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              if (controlador.isAnimating)
                OverflowBox(
                  maxWidth: lado,
                  maxHeight: lado,
                  child: Container(
                    width: widget.tamanho + (lado - widget.tamanho) * t,
                    height: widget.tamanho + (lado - widget.tamanho) * t,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          CoresTocaEssa.rosa.withValues(alpha: .45 * (1 - t)),
                    ),
                  ),
                ),
              Container(
                width: widget.tamanho,
                height: widget.tamanho,
                decoration: const BoxDecoration(
                  color: CoresTocaEssa.rosa,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Color(0x99FF4D9D), blurRadius: 8),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Barrinhas de equalizador da música tocando: sobem e descem fora de fase
/// durante o pulso e descansam em alturas diferentes.
class EqualizadorAoVivo extends StatefulWidget {
  const EqualizadorAoVivo({super.key, this.altura = 16});

  final double altura;

  @override
  State<EqualizadorAoVivo> createState() => _EqualizadorAoVivoState();
}

class _EqualizadorAoVivoState extends State<EqualizadorAoVivo>
    with SingleTickerProviderStateMixin, _Pulsante {
  static const _repouso = [.45, .85, .6, .35];

  @override
  Duration get duracaoDoPulso => const Duration(milliseconds: 1800);

  @override
  Widget build(BuildContext context) => SizedBox(
        height: widget.altura,
        child: AnimatedBuilder(
          animation: controlador,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < _repouso.length; i++) ...[
                if (i > 0) const SizedBox(width: 2),
                Container(
                  width: 3,
                  height: widget.altura * _alturaDa(i),
                  decoration: BoxDecoration(
                    color: CoresTocaEssa.rosa,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ],
          ),
        ),
      );

  // No pulso, cada barra oscila no seu ritmo; parada, fica no repouso.
  double _alturaDa(int barra) {
    final t = controlador.value;
    if (t == 0 || t == 1) return _repouso[barra];
    final onda = math.sin(t * math.pi * (3 + barra) + barra);
    return (_repouso[barra] + .35 * onda).clamp(.2, 1.0);
  }
}
