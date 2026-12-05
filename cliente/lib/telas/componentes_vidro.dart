import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema/tema_toca_essa.dart';

/// Cartão de vidro escuro: quase da cor do fundo, borda fina translúcida,
/// um brilho de 1 px no topo e sombra longa e difusa. É o cartão das
/// referências (21st, libraries.dev) no lugar do bloco roxo.
class CartaoVidro extends StatelessWidget {
  const CartaoVidro({
    super.key,
    required this.child,
    this.aoTocar,
    this.preenchimento = const EdgeInsets.all(EspacoTocaEssa.base),
    this.raio = RaioTocaEssa.cartao,
    this.atras,
  });

  final Widget child;
  final VoidCallback? aoTocar;
  final EdgeInsetsGeometry preenchimento;
  final double raio;

  /// Camada decorativa entre o vidro e o conteúdo, como os feixes de luz.
  final Widget? atras;

  @override
  Widget build(BuildContext context) {
    final borda = BorderRadius.circular(raio);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borda,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF18181C), Color(0xFF111114)],
        ),
        border: Border.all(color: CoresTocaEssa.bordaVidro),
        boxShadow: const [
          BoxShadow(
            color: Color(0x8C000000),
            blurRadius: 60,
            spreadRadius: -24,
            offset: Offset(0, 28),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borda,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: aoTocar,
            child: Stack(
              children: [
                if (atras case final camada?) Positioned.fill(child: camada),
                Padding(padding: preenchimento, child: child),
                Positioned(
                  top: 0,
                  left: raio,
                  right: raio,
                  child: const BrilhoDoTopo(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A luz batendo na quina de cima do vidro: 1 px que some nas pontas.
class BrilhoDoTopo extends StatelessWidget {
  const BrilhoDoTopo({super.key});

  @override
  Widget build(BuildContext context) => const IgnorePointer(
        child: SizedBox(
          height: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                Color(0x00FFFFFF),
                Color(0x40FFFFFF),
                Color(0x00FFFFFF),
              ]),
            ),
          ),
        ),
      );
}

/// Feixes de refletor descendo do alto, como luz de palco. Parados: sem
/// animação sem fim, que gasta bateria e trava o pumpAndSettle dos testes.
class FeixesDeLuz extends StatelessWidget {
  const FeixesDeLuz({super.key, this.cor = CoresTocaEssa.roxoClaro});

  final Color cor;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ExcludeSemantics(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _PintorDeFeixes(cor),
              size: Size.infinite,
            ),
          ),
        ),
      );
}

class _PintorDeFeixes extends CustomPainter {
  const _PintorDeFeixes(this.cor);

  final Color cor;

  // Onde cada feixe nasce e cai (fração da largura), largura e força.
  static const _feixes = [
    (.34, -.05, .10, .55),
    (.38, .14, .05, .40),
    (.43, .30, .08, .75),
    (.48, .47, .04, .45),
    (.52, .60, .09, .90),
    (.57, .76, .05, .50),
    (.62, .92, .08, .70),
    (.67, 1.08, .06, .45),
  ];

  @override
  void paint(Canvas canvas, Size tamanho) {
    final w = tamanho.width;
    final h = tamanho.height;
    if (w == 0 || h == 0) return;

    // Brilho do refletor no alto.
    canvas.drawRect(
      Offset.zero & tamanho,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -1.4),
          radius: 1.2,
          colors: [cor.withValues(alpha: .26), cor.withValues(alpha: 0)],
        ).createShader(Offset.zero & tamanho),
    );

    final desfoque = MaskFilter.blur(BlurStyle.normal, math.max(3, w * .008));
    for (final (topo, base, largura, forca) in _feixes) {
      final caminho = Path()
        ..moveTo(w * topo - w * .004, -h * .05)
        ..lineTo(w * topo + w * .004, -h * .05)
        ..lineTo(w * (base + largura / 2), h)
        ..lineTo(w * (base - largura / 2), h)
        ..close();
      canvas.drawPath(
        caminho,
        Paint()
          ..maskFilter = desfoque
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: .30 * forca),
              cor.withValues(alpha: .20 * forca),
              cor.withValues(alpha: 0),
            ],
            stops: const [0, .4, .85],
          ).createShader(Offset.zero & tamanho),
      );
    }
  }

  @override
  bool shouldRepaint(_PintorDeFeixes antigo) => antigo.cor != cor;
}

/// Grade de pontos discreta que some para baixo (libraries.dev).
class GradeDePontos extends StatelessWidget {
  const GradeDePontos({super.key});

  @override
  Widget build(BuildContext context) => const IgnorePointer(
        child: ExcludeSemantics(
          child: RepaintBoundary(
            child: CustomPaint(painter: _PintorDePontos(), size: Size.infinite),
          ),
        ),
      );
}

class _PintorDePontos extends CustomPainter {
  const _PintorDePontos();

  static const _passo = 22.0;

  @override
  void paint(Canvas canvas, Size tamanho) {
    final alcance = math.min(tamanho.height, 640.0);
    final pincel = Paint();
    for (var y = _passo / 2; y < alcance; y += _passo) {
      final forca = 1 - y / alcance;
      pincel.color = Color.fromRGBO(255, 255, 255, .07 * forca * forca);
      for (var x = _passo / 2; x < tamanho.width; x += _passo) {
        canvas.drawCircle(Offset(x, y), .9, pincel);
      }
    }
  }

  @override
  bool shouldRepaint(_PintorDePontos antigo) => false;
}

/// Fundo das telas novas: preto neutro, um brilho roxo bem fraco no alto e a
/// grade de pontos. Sem foto: o conteúdo é quem aparece.
class FundoNoturno extends StatelessWidget {
  const FundoNoturno({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(
            color: CoresTocaEssa.fundo,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -1.25),
                  radius: 1.1,
                  colors: [Color(0x2E9485E0), Color(0x009485E0)],
                ),
              ),
            ),
          ),
          const GradeDePontos(),
          child,
        ],
      );
}

/// Aviso de tela vazia ou de erro, no palco: ícone num círculo lavanda,
/// título e texto num cartão de vidro com luz, tudo no meio.
class AvisoNoPalco extends StatelessWidget {
  const AvisoNoPalco({
    super.key,
    required this.icone,
    required this.titulo,
    required this.descricao,
  });

  final IconData icone;
  final String titulo;
  final String descricao;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return CartaoVidro(
      raio: 28,
      atras: const FeixesDeLuz(),
      preenchimento: const EdgeInsets.all(EspacoTocaEssa.grande),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x26BCB1F1),
              ),
              child: Icon(icone, size: 30, color: CoresTocaEssa.roxoClaro),
            ),
          ),
          const SizedBox(height: EspacoTocaEssa.medio),
          Text(titulo, textAlign: TextAlign.center, style: texto.titleLarge),
          const SizedBox(height: EspacoTocaEssa.pequeno),
          Text(descricao,
              textAlign: TextAlign.center,
              style: texto.bodyMedium
                  ?.copyWith(color: CoresTocaEssa.textoSecundario)),
        ],
      ),
    );
  }
}

/// Tela inteira de aviso: fundo noturno, o aviso no meio e, se houver, a
/// ação logo abaixo dele.
class TelaDeAvisoNoPalco extends StatelessWidget {
  const TelaDeAvisoNoPalco({super.key, required this.aviso, this.acao});

  final AvisoNoPalco aviso;
  final Widget? acao;

  @override
  Widget build(BuildContext context) => FundoNoturno(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(EspacoTocaEssa.grande),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    aviso,
                    if (acao case final acao?) ...[
                      const SizedBox(height: EspacoTocaEssa.grande),
                      acao,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
