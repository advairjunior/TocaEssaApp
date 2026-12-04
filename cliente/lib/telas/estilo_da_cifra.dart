import 'package:flutter/material.dart';

import '../dominio/transpor_cifra.dart';
import '../tema/tema_toca_essa.dart';

/// Fonte da cifra: de largura fixa, para o acorde ficar em cima da sílaba,
/// e de traço cheio, para ler de longe no palco.
const familiaDaCifra = 'RedHatMono';

/// Branco um pouco suavizado: o branco puro no preto ofusca na leitura longa.
const corDaLetraDaCifra = Color(0xFFEDEDF0);

/// A fonte é variável: o peso vai também no eixo dela.
TextStyle estiloDaCifra({
  required double tamanho,
  double altura = 1.35,
  Color cor = corDaLetraDaCifra,
  FontWeight peso = FontWeight.w500,
}) =>
    TextStyle(
      fontFamily: familiaDaCifra,
      fontSize: tamanho,
      height: altura,
      // Sem o espaçamento que o campo herda do tema: cada letra ocupa 0,6
      // do tamanho, e a conta da largura da linha fecha.
      letterSpacing: 0,
      color: cor,
      fontWeight: peso,
      fontVariations: [FontVariation.weight(peso.value.toDouble())],
    );

/// Acordes em ouro e negrito, letra clara e a parte ("[Refrão]") em cinza:
/// cada tipo de linha se distingue pela cor e pelo peso.
TextStyle estiloDaLinhaDaCifra(String linha, {required double tamanho}) {
  if (linhaDeParte(linha)) {
    return estiloDaCifra(
        tamanho: tamanho,
        cor: CoresTocaEssa.textoSecundario,
        peso: FontWeight.w700);
  }
  if (linhaDeAcordes(linha)) {
    return estiloDaCifra(
        tamanho: tamanho, cor: CoresTocaEssa.ouro, peso: FontWeight.w700);
  }
  return estiloDaCifra(tamanho: tamanho);
}
