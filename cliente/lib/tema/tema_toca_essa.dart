import 'package:animations/animations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

const _deslizarParaOLado = SharedAxisPageTransitionsBuilder(
    transitionType: SharedAxisTransitionType.horizontal);

/// Pretos neutros, como nas referências (21st, Spell, libraries.dev): o roxo
/// aparece pouco e por isso chama atenção onde importa.
abstract final class CoresTocaEssa {
  static const fundo = Color(0xFF09090B);
  static const superficie = Color(0xFF131316);
  static const superficieElevada = Color(0xFF1B1B1F);
  static const borda = Color(0xFF27272A);

  /// Borda fina de vidro: branco translúcido sobre qualquer fundo.
  static const bordaVidro = Color(0x17FFFFFF);
  // Tema Palco Noturno: lavanda calma no lugar do roxo elétrico. A ação
  // principal é lavanda sólida; as médias, vidro com aro de luz.
  static const roxo = Color(0xFF9485E0);
  static const roxoClaro = Color(0xFFBCB1F1);
  static const rosa = Color(0xFFEE638A);

  /// Branco de controle (chave ligada).
  static const acao = Color(0xFFF4F4F5);

  /// Texto sobre a lavanda sólida.
  static const sobreLavanda = Color(0xFF121019);

  /// Borda que precisa aparecer (contornos, chips escolhidos).
  static const bordaForte = Color(0x33FFFFFF);
  static const texto = Color(0xFFFFFFFF);
  static const textoSecundario = Color(0xFFA1A1AA);

  // Cores de estado e de destaque usadas em várias telas.
  static const sucesso = Color(0xFF4ADE80);
  static const atencao = Color(0xFFFBBF24);
  static const perigo = Color(0xFFFB7185);
  static const ouro = Color(0xFFFFC857);
  static const destaqueFundo = Color(0xFF19181F);
  static const destaqueBorda = Color(0xFF2E2C38);
}

/// Escala de espaçamentos usada em todas as telas redesenhadas.
abstract final class EspacoTocaEssa {
  static const double mini = 4;
  static const double pequeno = 8;
  static const double medio = 12;
  static const double base = 16;
  static const double grande = 24;
  static const double enorme = 32;
}

abstract final class RaioTocaEssa {
  static const double campo = 14;
  static const double cartao = 20;
  static const double pilula = 999;
}

/// Geist no texto, Geist Mono nos números e Instrument Serif em itálico só
/// em palavras de efeito. Todas OFL e dentro do app (abre sem internet).
abstract final class TipografiaTocaEssa {
  static const familia = 'Geist';

  /// Algarismos de mesma largura: o relógio e os contadores não sacodem.
  static const numeros = TextStyle(
    fontFamily: 'GeistMono',
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// A serifa tem olho menor: no meio de um título, use uns 15% maior.
  static const serifa = TextStyle(
    fontFamily: 'InstrumentSerif',
    fontStyle: FontStyle.italic,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
}

/// Hierarquia dos botões: lavanda sólida (FilledButton) só na ação principal
/// da tela; vidro com aro de luz nas médias; contorno neutro no resto.
abstract final class EstiloDeBotao {
  static final vidroComLuz = OutlinedButton.styleFrom(
    minimumSize: const Size(48, 48),
    backgroundColor: const Color(0x1ABCB1F1),
    foregroundColor: const Color(0xFFE4DEFF),
    side: const BorderSide(color: Color(0x8CBCB1F1)),
    shape: const StadiumBorder(),
    textStyle: const TextStyle(
        fontFamily: TipografiaTocaEssa.familia, fontWeight: FontWeight.w600),
  ).copyWith(
    shadowColor: const WidgetStatePropertyAll(Color(0x80BCB1F1)),
    elevation: const WidgetStatePropertyAll(6),
  );
}

abstract final class TemaTocaEssa {
  static ThemeData get escuro {
    const esquema = ColorScheme.dark(
      primary: CoresTocaEssa.roxo,
      onPrimary: CoresTocaEssa.texto,
      primaryContainer: Color(0xFF1F1D2A),
      onPrimaryContainer: CoresTocaEssa.roxoClaro,
      secondary: CoresTocaEssa.roxoClaro,
      onSecondary: CoresTocaEssa.fundo,
      // Botão tonal (setas do leitor, rolar) em vidro neutro: sem isto, caía
      // no lavanda sólido e competia com a ação principal.
      secondaryContainer: Color(0xFF232329),
      onSecondaryContainer: CoresTocaEssa.texto,
      tertiary: CoresTocaEssa.rosa,
      onTertiary: CoresTocaEssa.texto,
      error: CoresTocaEssa.rosa,
      onError: CoresTocaEssa.texto,
      surface: CoresTocaEssa.superficie,
      onSurface: CoresTocaEssa.texto,
      outline: CoresTocaEssa.borda,
    );

    const textoBase = TextTheme(
      // Títulos com letras apertadas, como os das referências.
      headlineMedium: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w600,
          height: 1.15,
          letterSpacing: -1),
      headlineSmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          height: 1.2,
          letterSpacing: -.7),
      titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          height: 1.3,
          letterSpacing: -.4),
      titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          height: 1.4,
          letterSpacing: -.16),
      bodyLarge:
          TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 1.5),
      bodyMedium:
          TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.5),
      labelLarge:
          TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 1.3),
      labelMedium:
          TextStyle(fontSize: 12, fontWeight: FontWeight.w500, height: 1.3),
    );

    return ThemeData(
      brightness: Brightness.dark,
      colorScheme: esquema,
      fontFamily: TipografiaTocaEssa.familia,
      textTheme: textoBase.apply(
        fontFamily: TipografiaTocaEssa.familia,
        bodyColor: CoresTocaEssa.texto,
        displayColor: CoresTocaEssa.texto,
      ),
      scaffoldBackgroundColor: CoresTocaEssa.fundo,
      useMaterial3: true,
      // Tela nova chega deslizando para o lado. No iPhone e no Mac fica a
      // do sistema, que deixa voltar puxando da borda com o dedo.
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: _deslizarParaOLado,
        TargetPlatform.fuchsia: _deslizarParaOLado,
        TargetPlatform.linux: _deslizarParaOLado,
        TargetPlatform.windows: _deslizarParaOLado,
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      }),
      appBarTheme: const AppBarTheme(
        backgroundColor: CoresTocaEssa.fundo,
        foregroundColor: CoresTocaEssa.texto,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: TipografiaTocaEssa.familia,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: CoresTocaEssa.texto,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: CoresTocaEssa.superficie,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: CoresTocaEssa.bordaVidro),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF111114),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        labelStyle: const TextStyle(color: CoresTocaEssa.textoSecundario),
        // Dica legível no bar escuro (contraste 4,5+), mais apagada que o rótulo.
        hintStyle: const TextStyle(color: Color(0xFF85858F)),
        border: _borda(CoresTocaEssa.borda),
        enabledBorder: _borda(CoresTocaEssa.borda),
        focusedBorder: _borda(CoresTocaEssa.roxoClaro, largura: 1.2),
        errorBorder: _borda(CoresTocaEssa.rosa),
        focusedErrorBorder: _borda(CoresTocaEssa.rosa, largura: 1.5),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 56),
          backgroundColor: CoresTocaEssa.roxoClaro,
          foregroundColor: CoresTocaEssa.sobreLavanda,
          disabledBackgroundColor: const Color(0x14FFFFFF),
          disabledForegroundColor: const Color(0xFF71717A),
          textStyle: const TextStyle(
              fontFamily: TipografiaTocaEssa.familia,
              fontWeight: FontWeight.w600),
          shape: const StadiumBorder(),
        ),
      ),
      // Escolha segmentada: a opção marcada em vidro lavanda, como a ação
      // média; as outras em cinza, sobre o fundo.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((estados) =>
              estados.contains(WidgetState.selected)
                  ? const Color(0x38BCB1F1)
                  : Colors.transparent),
          foregroundColor: WidgetStateProperty.resolveWith((estados) =>
              estados.contains(WidgetState.selected)
                  ? const Color(0xFFE4DEFF)
                  : CoresTocaEssa.textoSecundario),
          side: const WidgetStatePropertyAll(
              BorderSide(color: CoresTocaEssa.bordaForte)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 56),
          foregroundColor: CoresTocaEssa.texto,
          side: const BorderSide(color: CoresTocaEssa.bordaForte),
          textStyle: const TextStyle(
              fontFamily: TipografiaTocaEssa.familia,
              fontWeight: FontWeight.w600),
          shape: const StadiumBorder(),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        shape: StadiumBorder(),
        backgroundColor: Color(0xF21C1C21),
        foregroundColor: CoresTocaEssa.texto,
        elevation: 0,
        highlightElevation: 0,
      ),
      chipTheme: const ChipThemeData(
        shape: StadiumBorder(),
        backgroundColor: Colors.transparent,
        // Marcado em vidro lavanda, como a escolha segmentada.
        selectedColor: Color(0x38BCB1F1),
        checkmarkColor: Color(0xFFE4DEFF),
        side: BorderSide(color: CoresTocaEssa.bordaVidro),
        labelStyle: TextStyle(
            fontFamily: TipografiaTocaEssa.familia,
            fontWeight: FontWeight.w500,
            color: CoresTocaEssa.texto),
      ),
      // Chave em branco e preto, como nas referências.
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((estados) =>
            estados.contains(WidgetState.selected)
                ? CoresTocaEssa.fundo
                : const Color(0xFF71717A)),
        trackColor: WidgetStateProperty.resolveWith((estados) =>
            estados.contains(WidgetState.selected)
                ? CoresTocaEssa.acao
                : const Color(0x14FFFFFF)),
        trackOutlineColor: WidgetStateProperty.resolveWith((estados) =>
            estados.contains(WidgetState.selected)
                ? Colors.transparent
                : CoresTocaEssa.bordaForte),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: CoresTocaEssa.roxoClaro),
      ),
      dividerTheme:
          const DividerThemeData(color: CoresTocaEssa.borda, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: CoresTocaEssa.superficieElevada,
        contentTextStyle: const TextStyle(
            fontFamily: TipografiaTocaEssa.familia, color: CoresTocaEssa.texto),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      // O trilho precisa contrastar com o preenchimento: sem isso, uma barra
      // em 0% parecia cheia.
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: CoresTocaEssa.roxoClaro,
        linearTrackColor: CoresTocaEssa.borda,
      ),
      // A descrição da linha fica em cinza e menor: o título manda.
      listTileTheme: const ListTileThemeData(
        iconColor: CoresTocaEssa.roxoClaro,
        subtitleTextStyle: TextStyle(
            fontFamily: TipografiaTocaEssa.familia,
            fontSize: 14,
            height: 1.35,
            color: CoresTocaEssa.textoSecundario),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: CoresTocaEssa.superficie,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: const Color(0xFF0E0E11),
        surfaceTintColor: Colors.transparent,
        // Indicador discreto: o roxo marca a aba sem gritar.
        indicatorColor: const Color(0x1AFFFFFF),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((estados) => TextStyle(
              fontFamily: TipografiaTocaEssa.familia,
              fontSize: 11,
              fontWeight: estados.contains(WidgetState.selected)
                  ? FontWeight.w600
                  : FontWeight.w500,
              color: CoresTocaEssa.texto,
            )),
        iconTheme: WidgetStateProperty.resolveWith((estados) => IconThemeData(
              size: 22,
              color: estados.contains(WidgetState.selected)
                  ? CoresTocaEssa.texto
                  : CoresTocaEssa.textoSecundario,
            )),
      ),
    );
  }

  static OutlineInputBorder _borda(Color cor, {double largura = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: cor, width: largura),
      );
}
