import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('página do app nasce com o fundo escuro enquanto o Flutter carrega',
      () {
    final html = File('web/index.html').readAsStringSync();

    expect(html, contains('background-color: #09090B'));
  });

  test('a página conhece a fonte da cifra para o campo do navegador', () {
    // No Safari do iPhone o cursor do editor é posto pelo campo do navegador;
    // com outra fonte, o toque num acorde caía algumas letras para o lado.
    final html = File('web/index.html').readAsStringSync();

    expect(html, contains("font-family: 'RedHatMono'"));
    expect(html, contains('assets/assets/fontes/RedHatMono.ttf'));
  });

  test('a espera mostra uma barra que anda com o que já baixou', () {
    // No 4G fraco do bar o app leva uns 14 s para abrir: a barra mostra que
    // está andando, para a pessoa não desistir antes.
    final html = File('web/index.html').readAsStringSync();

    expect(html, contains('role="progressbar"'));
    expect(html, contains('id="barra-do-carregamento"'));
    // Avança quando cada parte grande chega: o código e o motor do Flutter.
    expect(html, contains('PerformanceObserver'));
    expect(html, contains('main.dart.js'));
    expect(html, contains('canvaskit'));
    // E fecha em 100% quando o app desenha a primeira tela.
    expect(html, contains('flutter-first-frame'));
  });
}
