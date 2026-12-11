/// Tira o que vem junto ao copiar uma cifra do site e não serve no palco:
/// tablaturas, cabeçalho e rodapé do site e linhas em branco a mais. Tom,
/// capotraste, partes, acordes e letra ficam.
library;

import 'ajustar_cifra.dart';

// "E|---3---|", "e|--5/7h9--|": corda e traços da tablatura.
final _linhaDeTablatura =
    RegExp(r'^\s*[A-Ga-g][#b]?\s*\|[-0-9a-zA-Z|/\\~()*.^ ]*-[-0-9a-zA-Z|/\\~()*.^ ]*\|?$');
final _parteDaTablatura = RegExp(r'^\s*Parte \d+ de \d+$', caseSensitive: false);
final _nomeDaParte = RegExp(r'^\s*\[[^\]]*\]$');
// Só no começo da cifra.
final _cabecalhoDoSite = RegExp(r'^\s*(Cifra:|Exibir cifra simplificada)',
    caseSensitive: false);
// Só no fim da cifra, para não tirar letra que comece igual.
final _rodapeDoSite = RegExp(
    r'^\s*(Composição( de|:)|Colaboração e revisão|Enviada por|'
    r'Essa informação está errada|Exibir cifra simplificada|Cifra Club)',
    caseSensitive: false);

/// Ajusta os espaços ([ajustarCifraColada]) e tira o que polui a cifra.
String limparCifraColada(String texto) {
  final linhas = ajustarCifraColada(texto)
      .split('\n')
      .where((linha) =>
          !_linhaDeTablatura.hasMatch(linha) &&
          !_parteDaTablatura.hasMatch(linha))
      .toList();
  _tirarDoComeco(linhas, _cabecalhoDoSite);
  _tirarDoFim(linhas, _rodapeDoSite);
  return _juntarLinhasEmBranco(_tirarPartesVazias(linhas)).join('\n');
}

bool _emBranco(String linha) => linha.trim().isEmpty;

void _tirarDoComeco(List<String> linhas, RegExp lixo) {
  while (linhas.isNotEmpty &&
      (_emBranco(linhas.first) || lixo.hasMatch(linhas.first))) {
    linhas.removeAt(0);
  }
}

/// O rodapé do site vem depois de uma linha em branco: sai o último bloco
/// quando todas as linhas dele são rodapé, até sobrar um bloco de cifra.
void _tirarDoFim(List<String> linhas, RegExp lixo) {
  while (true) {
    while (linhas.isNotEmpty && _emBranco(linhas.last)) {
      linhas.removeLast();
    }
    final inicio = linhas.lastIndexWhere(_emBranco) + 1;
    if (inicio == 0 || !linhas.skip(inicio).every(lixo.hasMatch)) return;
    linhas.removeRange(inicio, linhas.length);
  }
}

/// "[Tab - Solo]" sem nada embaixo (a tablatura já saiu) também sai.
List<String> _tirarPartesVazias(List<String> linhas) => [
      for (var i = 0; i < linhas.length; i++)
        if (!_nomeDaParte.hasMatch(linhas[i]) || _temConteudoDepois(linhas, i))
          linhas[i],
    ];

bool _temConteudoDepois(List<String> linhas, int indice) {
  for (final linha in linhas.skip(indice + 1)) {
    if (_emBranco(linha)) continue;
    return !_nomeDaParte.hasMatch(linha);
  }
  return false;
}

List<String> _juntarLinhasEmBranco(List<String> linhas) {
  final saida = <String>[];
  for (final linha in linhas) {
    if (_emBranco(linha) && (saida.isEmpty || _emBranco(saida.last))) continue;
    saida.add(linha);
  }
  if (saida.isNotEmpty && _emBranco(saida.last)) saida.removeLast();
  return saida;
}
