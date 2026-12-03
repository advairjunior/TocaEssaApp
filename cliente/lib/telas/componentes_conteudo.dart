import 'package:flutter/material.dart';

// Onde fica o conteúdo das telas no celular: largura máxima de 560 e
// margem de 20, rolando.

class ConteudoMobile extends StatelessWidget {
  const ConteudoMobile({super.key, required this.filho});
  final Widget filho;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: filho,
            ),
          ),
        ),
      );
}

/// Como [ConteudoMobile], para listas longas: as [quantidade] linhas só são
/// montadas quando aparecem na tela, entre o [cabecalho] e o [rodape].
class ConteudoMobileEmLista extends StatelessWidget {
  const ConteudoMobileEmLista({
    super.key,
    this.cabecalho = const [],
    required this.quantidade,
    required this.construir,
    this.rodape = const [],
  });

  final List<Widget> cabecalho;
  final int quantidade;
  final IndexedWidgetBuilder construir;
  final List<Widget> rodape;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: cabecalho.length + quantidade + rodape.length,
              itemBuilder: (context, indice) => indice < cabecalho.length
                  ? cabecalho[indice]
                  : indice < cabecalho.length + quantidade
                      ? construir(context, indice - cabecalho.length)
                      : rodape[indice - cabecalho.length - quantidade],
            ),
          ),
        ),
      );
}
