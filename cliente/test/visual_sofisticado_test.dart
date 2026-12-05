import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/dominio/modelos.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';
import 'package:toca_essa_app/telas/cartao_pedido_artista.dart';
import 'package:toca_essa_app/telas/componentes_vidro.dart';

Future<void> _mostrar(WidgetTester tester, Widget filho) =>
    tester.pumpWidget(MaterialApp(
      theme: TemaTocaEssa.escuro,
      home: Scaffold(body: filho),
    ));

void main() {
  test('dica dos campos legível no bar escuro: contraste de pelo menos 4,5',
      () {
    double contraste(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return (x > y ? x + .05 : y + .05) / (x > y ? y + .05 : x + .05);
    }

    final campos = TemaTocaEssa.escuro.inputDecorationTheme;
    final dica = campos.hintStyle!.color!;
    for (final fundo in [
      campos.fillColor!,
      CoresTocaEssa.fundo,
      const Color(0xFF18181C), // cartão de vidro
    ]) {
      expect(contraste(dica, fundo), greaterThanOrEqualTo(4.5),
          reason: 'dica sobre $fundo');
    }
    // Continua mais apagada que o rótulo, para não parecer texto digitado.
    expect(dica.computeLuminance(),
        lessThan(CoresTocaEssa.textoSecundario.computeLuminance()));
  });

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

  group('tema Palco Noturno', () {
    test('o roxo virou lavanda: menos saturado', () {
      for (final cor in [CoresTocaEssa.roxo, CoresTocaEssa.roxoClaro]) {
        expect(HSLColor.fromColor(cor).saturation, lessThan(.75));
      }
      expect(HSLColor.fromColor(CoresTocaEssa.destaqueFundo).saturation,
          lessThan(.25));
    });

    test('a ação principal é lavanda sólida, com texto escuro', () {
      final estilo = TemaTocaEssa.escuro.filledButtonTheme.style!;
      expect(estilo.backgroundColor!.resolve({}), CoresTocaEssa.roxoClaro);
      expect(estilo.foregroundColor!.resolve({})!.computeLuminance(),
          lessThan(.05));
    });

    test('a ação média é vidro com aro de luz lavanda', () {
      final estilo = EstiloDeBotao.vidroComLuz;
      expect(estilo.backgroundColor!.resolve({})!.a, lessThan(.2));
      final aro = estilo.side!.resolve({})!;
      expect(aro.color.withValues(alpha: 1), CoresTocaEssa.roxoClaro);
      expect(aro.color.a, greaterThan(.4));
    });

    test('botão tonal é vidro neutro: lavanda sólida só na ação principal', () {
      final esquema = TemaTocaEssa.escuro.colorScheme;
      expect(esquema.secondaryContainer.computeLuminance(), lessThan(.1));
      expect(esquema.onSecondaryContainer, CoresTocaEssa.texto);
    });

    test('o botão flutuante é vidro escuro, não compete com a ação', () {
      final fab = TemaTocaEssa.escuro.floatingActionButtonTheme;
      expect(fab.backgroundColor!.computeLuminance(), lessThan(.1));
      expect(fab.foregroundColor, CoresTocaEssa.texto);
    });

    test('descrição das linhas em cinza, menor que o título', () {
      final tema = TemaTocaEssa.escuro;
      final descricao = tema.listTileTheme.subtitleTextStyle!;
      expect(descricao.color, CoresTocaEssa.textoSecundario);
      expect(descricao.fontSize, 14);
    });

    test('chip marcado em vidro lavanda, como a escolha segmentada', () {
      final chip = TemaTocaEssa.escuro.chipTheme;
      expect(chip.selectedColor, const Color(0x38BCB1F1));
      expect(chip.checkmarkColor, const Color(0xFFE4DEFF));
    });

    test('escolha segmentada marca a opção em vidro lavanda', () {
      final estilo = TemaTocaEssa.escuro.segmentedButtonTheme.style!;
      const marcado = {WidgetState.selected};
      expect(estilo.backgroundColor!.resolve(marcado), const Color(0x38BCB1F1));
      expect(estilo.foregroundColor!.resolve(marcado), const Color(0xFFE4DEFF));
      expect(
          estilo.foregroundColor!.resolve({}), CoresTocaEssa.textoSecundario);
      expect(estilo.backgroundColor!.resolve({}), Colors.transparent);
    });

    test('chave, barra de baixo e botão de contorno em branco, sem roxo', () {
      final tema = TemaTocaEssa.escuro;
      const ligado = {WidgetState.selected};
      expect(tema.switchTheme.trackColor!.resolve(ligado)!.computeLuminance(),
          greaterThan(.8));
      expect(tema.navigationBarTheme.iconTheme!.resolve(ligado)!.color,
          CoresTocaEssa.texto);
      final contorno = tema.outlinedButtonTheme.style!;
      expect(contorno.foregroundColor!.resolve({}), CoresTocaEssa.texto);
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

  testWidgets('a música no palco do artista é vidro com luz de palco',
      (tester) async {
    await _mostrar(
        tester,
        CartaoPedidoArtista(
          destaque: true,
          pedido: PedidoMusical(
            id: '1',
            apresentacaoId: '2',
            musica: 'Tempo Perdido',
            nomeSolicitante: 'Bruno',
            status: StatusPedidoMusical.tocandoAgora,
            criadoEm: DateTime.utc(2026, 12, 3),
          ),
          alterar: (_) {},
        ));

    expect(find.byType(CartaoVidro), findsOneWidget);
    expect(find.byType(FeixesDeLuz), findsOneWidget);
  });
}
