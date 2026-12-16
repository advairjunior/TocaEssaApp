import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:toca_essa_app/infraestrutura/api_toca_essa.dart';
import 'package:toca_essa_app/telas/gerenciar_repertorios.dart';

const _comoJson = {'content-type': 'application/json; charset=utf-8'};

Map<String, Object?> _musica(String id, String titulo) => {
      'id': id,
      'repertorioId': 'r1',
      'titulo': titulo,
      'artista': null,
      'tom': null,
      'ordem': 0,
    };

/// O acervo com duas músicas e, no servidor, as cifras sem música.
Future<List<http.Request>> _abrir(WidgetTester tester,
    {required List<Map<String, Object?>> semMusica,
    int respostaAoLigar = 204}) async {
  final requisicoes = <http.Request>[];
  final cliente = MockClient((requisicao) async {
    requisicoes.add(requisicao);
    final caminho = requisicao.url.path;
    if (caminho.endsWith('/cifras/sem-musica')) {
      return http.Response(jsonEncode(semMusica), 200, headers: _comoJson);
    }
    if (caminho.endsWith('/musica') && requisicao.method == 'PUT') {
      if (respostaAoLigar != 204) {
        return http.Response(
            jsonEncode({'mensagem': 'Essa música já tem cifra colada.'}),
            respostaAoLigar,
            headers: _comoJson);
      }
      semMusica.clear();
      return http.Response('', 204);
    }
    if (caminho.endsWith('/pedidas-fora')) {
      return http.Response('[]', 200, headers: _comoJson);
    }
    return http.Response(
        jsonEncode([
          {
            'id': 'r1',
            'artistaId': 'a1',
            'nome': 'Forró',
            'musicas': [
              _musica('m1', 'Asa Branca'),
              _musica('m2', 'Pout-pourri de Xote'),
            ],
          },
        ]),
        200,
        headers: _comoJson);
  });
  await tester.pumpWidget(MaterialApp(
    home: GerenciarRepertorios(
      api: ApiTocaEssa(cliente: cliente, enderecoBase: 'http://teste'),
    ),
  ));
  await tester.pumpAndSettle();
  return requisicoes;
}

Map<String, Object?> _xote() => {
      'id': 'c1',
      'musica': 'Xote',
      'artista': null,
      'inicio': 'G   D\nXote das meninas\nC   G',
      'atualizadaEm': '2026-12-10T20:00:00Z',
    };

void main() {
  testWidgets('cifra que nenhuma música usa aparece e volta para uma música',
      (tester) async {
    final requisicoes = await _abrir(tester, semMusica: [_xote()]);

    expect(find.text('Cifras sem música'), findsOneWidget);
    expect(find.text('Xote'), findsOneWidget);
    expect(find.textContaining('Xote das meninas'), findsOneWidget);

    await tester.tap(find.text('Ligar a uma música'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'xote');
    await tester.pumpAndSettle();
    expect(find.text('Asa Branca'), findsNothing);
    await tester.tap(find.text('Pout-pourri de Xote'));
    await tester.pumpAndSettle();

    final ligar = requisicoes.singleWhere((r) => r.method == 'PUT');
    expect(ligar.url.path, '/api/artista/cifras/c1/musica');
    expect(jsonDecode(ligar.body), {'musicaId': 'm2'});
    expect(find.text('Cifra ligada a Pout-pourri de Xote.'), findsOneWidget);
    expect(find.text('Cifras sem música'), findsNothing);
  });

  testWidgets('sem cifra solta, o cartão não aparece', (tester) async {
    await _abrir(tester, semMusica: []);

    expect(find.text('Cifras sem música'), findsNothing);
  });

  testWidgets('música que já tem cifra: avisa e a cifra continua na lista',
      (tester) async {
    await _abrir(tester, semMusica: [_xote()], respostaAoLigar: 409);

    await tester.tap(find.text('Ligar a uma música'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Asa Branca'));
    await tester.pumpAndSettle();

    expect(find.text('Essa música já tem cifra colada.'), findsOneWidget);
    expect(find.text('Cifras sem música'), findsOneWidget);
  });
}
