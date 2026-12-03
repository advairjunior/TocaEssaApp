import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';
import 'package:toca_essa_app/telas/componentes_vidro.dart';

Future<void> _mostrar(WidgetTester tester, Widget filho) =>
    tester.pumpWidget(MaterialApp(
      theme: TemaTocaEssa.escuro,
      home: Scaffold(body: filho),
    ));

void main() {
  group('tipografia', () {
    test('o app escreve em Geist, com títulos de letras apertadas', () {
      final tema = TemaTocaEssa.escuro;
      expect(tema.textTheme.bodyMedium?.fontFamily, 'Geist');
      for (final estilo in [
        tema.textTheme.headlineMedium,
        tema.textTheme.headlineSmall,
        tema.textTheme.titleLarge,
      ]) {
        expect(estilo?.letterSpacing, lessThan(0));
      }
    });

    test('números em Geist Mono e destaque em serifa itálica', () {
      expect(TipografiaTocaEssa.numeros.fontFamily, 'GeistMono');
      expect(TipografiaTocaEssa.numeros.fontFeatures,
          contains(const FontFeature.tabularFigures()));
      expect(TipografiaTocaEssa.serifa.fontFamily, 'InstrumentSerif');
      expect(TipografiaTocaEssa.serifa.fontStyle, FontStyle.italic);
    });

    test('as fontes vão dentro do app, com licença, para abrir sem internet',
        () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      for (final arquivo in [
        'Geist-Regular.ttf',
        'Geist-Medium.ttf',
        'Geist-SemiBold.ttf',
        'Geist-Bold.ttf',
        'GeistMono-Regular.ttf',
        'GeistMono-Medium.ttf',
        'InstrumentSerif-Italic.ttf',
      ]) {
        expect(pubspec, contains('assets/fontes/$arquivo'));
        expect(File('assets/fontes/$arquivo').existsSync(), isTrue,
            reason: arquivo);
      }
      expect(File('assets/fontes/OFL-Geist.txt').existsSync(), isTrue);
      expect(
          File('assets/fontes/OFL-InstrumentSerif.txt').existsSync(), isTrue);
    });
  });

  group('cartão de vidro', () {
    testWidgets('borda fina translúcida e brilho no topo', (tester) async {
      await _mostrar(tester, const CartaoVidro(child: Text('Bar do Zé')));

      final caixa = tester.widget<DecoratedBox>(find
          .descendant(
              of: find.byType(CartaoVidro), matching: find.byType(DecoratedBox))
          .first);
      final borda = ((caixa.decoration as BoxDecoration).border! as Border).top;
      expect(borda.width, 1);
      expect(borda.color.a, lessThan(.2));
      expect(find.byType(BrilhoDoTopo), findsOneWidget);
      expect(find.text('Bar do Zé'), findsOneWidget);
    });

    testWidgets('tocável quando recebe ao tocar', (tester) async {
      var tocou = false;
      await _mostrar(tester,
          CartaoVidro(aoTocar: () => tocou = true, child: const Text('Abrir')));

      await tester.tap(find.text('Abrir'));
      expect(tocou, isTrue);
    });
  });

  group('luz de palco', () {
    testWidgets('feixes ficam parados, não tocáveis e fora do leitor de tela',
        (tester) async {
      await _mostrar(tester, const SizedBox(height: 200, child: FeixesDeLuz()));

      expect(tester.hasRunningAnimations, isFalse);
      expect(
          find.descendant(
              of: find.byType(FeixesDeLuz),
              matching: find.byType(IgnorePointer)),
          findsOneWidget);
      expect(
          find.descendant(
              of: find.byType(FeixesDeLuz),
              matching: find.byType(ExcludeSemantics)),
          findsOneWidget);
    });

    testWidgets('fundo noturno mostra o conteúdo por cima da grade de pontos',
        (tester) async {
      await _mostrar(
          tester, const FundoNoturno(child: Center(child: Text('conteúdo'))));

      expect(find.text('conteúdo'), findsOneWidget);
      expect(find.byType(GradeDePontos), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  test('a página de carregamento já nasce na cor do fundo e conhece a Geist',
      () {
    final html = File('web/index.html').readAsStringSync();
    final fundo = CoresTocaEssa.fundo.toARGB32() & 0xFFFFFF;
    expect(
        html,
        contains('background-color: '
            '#${fundo.toRadixString(16).padLeft(6, '0').toUpperCase()}'));
    // No Safari do iPhone o campo do navegador põe o cursor: mesma fonte.
    expect(html, contains("font-family: 'Geist'"));
  });
}
