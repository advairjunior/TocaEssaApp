import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/dominio/limpar_cifra.dart';

void main() {
  test('tira as tablaturas e a parte que só tinha tablatura', () {
    const colada = '''[Intro] G  D  Em  C

[Tab - Solo]

Parte 1 de 2
E|-------------------------|
B|-----3-----3h5-----------|
G|---0---0-------0---------|
D|-------------------------|
A|-------------------------|
E|-3-----------------------|

Parte 2 de 2
e|--5/7--7\\5--(7)--x--|
B|-------------------|

[Refrão]
       G                D
Quero ver você voltar''';
    expect(limparCifraColada(colada), '''[Intro] G  D  Em  C

[Refrão]
       G                D
Quero ver você voltar''');
  });

  test('tira o rodapé e o cabeçalho do site e mantém tom e capotraste', () {
    const colada = '''Cifra: Principal (violão e guitarra)
Tom: G
Capotraste na 2ª casa

G
Letra

Composição de Fulano de Tal. Essa informação está errada? Nos avise.
Colaboração e revisão: Beltrano
Enviada por Ciclano
Exibir cifra simplificada''';
    expect(limparCifraColada(colada), '''Tom: G
Capotraste na 2ª casa

G
Letra''');
  });

  test('junta linhas em branco seguidas e tira as do começo e do fim', () {
    expect(limparCifraColada('\n\n  \nG\nLetra\n\n\n\nD\nMais\n\n'),
        'G\nLetra\n\nD\nMais');
  });

  test('continua com o ajuste dos espaços e mantém o alinhamento', () {
    expect(limparCifraColada('\tG    \r\n    Pra não ver'),
        '        G\n    Pra não ver');
  });

  test('letra que começa com as mesmas palavras do rodapé não sai', () {
    const cifra = 'G\nEnviada por Deus, ela chegou';
    expect(limparCifraColada(cifra), cifra);
  });
}
