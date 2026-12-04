import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/dominio/transpor_cifra.dart';
import 'package:toca_essa_app/telas/estilo_da_cifra.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';

void main() {
  test('linha só com o nome da parte é marcador, não letra nem acorde', () {
    expect(linhaDeParte('[Refrão]'), isTrue);
    expect(linhaDeParte('  [Intro]  '), isTrue);
    expect(linhaDeParte('[Intro] G D/F# Em C'), isFalse);
    expect(linhaDeParte('Quando eu digo [sim]'), isFalse);
    expect(linhaDeParte(''), isFalse);
  });

  test('a cifra usa a Red Hat Mono, de largura fixa', () {
    for (final linha in ['G   D', 'Quando eu digo', '[Refrão]']) {
      expect(
          estiloDaLinhaDaCifra(linha, tamanho: 16).fontFamily, familiaDaCifra);
    }
    expect(familiaDaCifra, 'RedHatMono');
  });

  test('sem espaço extra entre as letras: a conta da largura fecha', () {
    // O campo de texto herda 0,5 de espaçamento do tema; com ele, a linha
    // comprida do editor quebrava e o acorde saía de cima da sílaba.
    for (final linha in ['G   D', 'Quando eu digo', '[Refrão]']) {
      expect(estiloDaLinhaDaCifra(linha, tamanho: 16).letterSpacing, 0);
    }
    expect(estiloDaCifra(tamanho: 15).letterSpacing, 0);
  });

  test('acordes em ouro e negrito; letra clara; parte em cinza', () {
    final acordes = estiloDaLinhaDaCifra('G    D/F#', tamanho: 16);
    expect(acordes.color, CoresTocaEssa.ouro);
    expect(acordes.fontWeight, FontWeight.w700);

    final letra = estiloDaLinhaDaCifra('Quando eu digo', tamanho: 16);
    expect(letra.color, corDaLetraDaCifra);
    expect(letra.fontWeight, FontWeight.w500);

    final parte = estiloDaLinhaDaCifra('[Refrão]', tamanho: 16);
    expect(parte.color, CoresTocaEssa.textoSecundario);
    expect(parte.fontWeight, FontWeight.w700);
    expect(parte.fontSize, 16);
  });
}
