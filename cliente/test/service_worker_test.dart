import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// O app abre sem internet pelo service worker do TocaEssa. O teste de
/// verdade (abrir, desligar a rede e recarregar) roda no navegador; aqui
/// fica a guarda do que um `flutter create` ou uma atualização do Flutter
/// poderia desfazer sem avisar.
void main() {
  final bootstrap = File('web/flutter_bootstrap.js');
  final trabalhador = File('web/sw_toca_essa.js');

  test('o carregamento registra o service worker do TocaEssa', () {
    final texto = bootstrap.readAsStringSync();
    expect(texto, contains('{{flutter_js}}'));
    expect(texto, contains('{{flutter_build_config}}'));
    expect(texto, contains("register('sw_toca_essa.js')"));
  });

  test('o service worker do Flutter não é registrado por cima do nosso', () {
    // No mesmo escopo, o do Flutter substitui o nosso e se desinstala.
    expect(bootstrap.readAsStringSync(), isNot(contains('serviceWorkerSettings')));
  });

  test('a API e as fotos ficam fora do service worker', () {
    // As leituras do artista já são guardadas pelo ClienteHttpComReserva,
    // e o tempo real não pode ser respondido por uma cópia velha.
    final texto = trabalhador.readAsStringSync();
    expect(texto, contains("'/api/'"));
    expect(texto, contains("'/arquivos/'"));
  });

  test('o service worker mostra o aviso que chega e abre o app', () {
    final texto = trabalhador.readAsStringSync();
    expect(texto, contains("addEventListener('push'"));
    expect(texto, contains('showNotification'));
    expect(texto, contains("addEventListener('notificationclick'"));
  });
}
