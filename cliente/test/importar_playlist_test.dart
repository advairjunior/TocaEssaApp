import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:toca_essa_app/dominio/modelos.dart';
import 'package:toca_essa_app/infraestrutura/api_toca_essa.dart';
import 'package:toca_essa_app/telas/componentes_formulario.dart';
import 'package:toca_essa_app/telas/gerenciar_repertorios.dart';
import 'package:toca_essa_app/telas/noite_de_karaoke_dono.dart';

// A playlist do YouTube é do karaokê: entra pela noite de karaokê, não por
// Meus repertórios.

const _json = {'content-type': 'application/json; charset=utf-8'};
const _naoEncontrada =
    'Playlist não encontrada. Ela precisa ser pública ou não listada.';

ApiTocaEssa _api(http.Response Function(http.Request) responder) =>
    ApiTocaEssa(cliente: MockClient((r) async => responder(r)),
        enderecoBase: 'http://teste')
      ..definirTokenArtista('TOKEN');

void main() {
  testWidgets('meus repertórios não importa playlist do YouTube',
      (tester) async {
    final api = _api((_) => http.Response('[]', 200, headers: _json));
    await tester.pumpWidget(MaterialApp(home: GerenciarRepertorios(api: api)));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Importar playlist do YouTube'), findsNothing);
    expect(find.byTooltip('Novo repertório'), findsOneWidget);
  });

  testWidgets('no karaokê, playlist privada ou link errado mostra o motivo',
      (tester) async {
    final api = _api((requisicao) => switch (requisicao.url.path) {
          '/api/artista/repertorios' =>
            http.Response('[]', 200, headers: _json),
          '/api/artista/repertorios/playlist' => http.Response(
              jsonEncode({'mensagem': _naoEncontrada}), 404,
              headers: _json),
          _ => http.Response(
              jsonEncode({
                'cantando': null,
                'proximo': null,
                'repertorioId': null,
                'modo': 'Livre',
                'sorteada': false,
                'podeSortearDeNovo': true,
                'ordem': [],
                'foraDaOrdem': [],
              }),
              200,
              headers: _json),
        });
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: NoiteDeKaraokeDoDono(
                api: api,
                apresentacao: Apresentacao.deJson({
                  'id': 'k1',
                  'nome': 'Karaokê de sexta',
                  'data': '2026-10-30',
                  'local': 'Casa',
                  'codigo': 'KARA01',
                  'perfilArtistico': {'id': 'pa', 'nomeArtistico': 'Advair'},
                  'tipo': 'Karaoke',
                })))));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Colar link do YouTube'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.descendant(
            of: find.widgetWithText(CampoTexto, 'Link da playlist'),
            matching: find.byType(TextField)),
        'https://youtube.com/playlist?list=PLerrado');
    await tester.tap(find.text('Ler playlist'));
    await tester.pumpAndSettle();

    expect(find.text(_naoEncontrada), findsOneWidget);
  });
}
