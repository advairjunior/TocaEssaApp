import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toca_essa_app/infraestrutura/api_toca_essa.dart';
import 'package:toca_essa_app/main.dart';
import 'package:toca_essa_app/telas/area_do_publico.dart';
import 'package:toca_essa_app/telas/artista_pelo_qr.dart';
import 'package:toca_essa_app/telas/componentes_vidro.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';

const _json = {'content-type': 'application/json; charset=utf-8'};

late List<http.Request> _pedidos;

ApiTocaEssa _api({Map<String, Object?>? artista}) {
  _pedidos = [];
  return ApiTocaEssa(
    enderecoBase: 'http://teste',
    cliente: MockClient((pedido) async {
      _pedidos.add(pedido);
      if (pedido.url.path.startsWith('/api/publico/artistas/')) {
        return artista == null
            ? http.Response('', 404)
            : http.Response(jsonEncode(artista), 200, headers: _json);
      }
      return http.Response('{}', 404, headers: _json);
    }),
  );
}

Future<void> _abrirPeloLink(WidgetTester tester, ApiTocaEssa api) async {
  SharedPreferences.setMockInitialValues({});
  tester.binding.platformDispatcher.defaultRouteNameTestValue = '/a/abc234';
  addTearDown(tester.binding.platformDispatcher.clearDefaultRouteNameTestValue);
  await tester.pumpWidget(TocaEssaApp(api: api));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('com show, o QR fixo abre a área do público daquele show',
      (tester) async {
    await _abrirPeloLink(
        tester,
        _api(artista: {
          'nomeArtistico': 'Advair',
          'codigoDoShow': 'XYZ789',
          'dataDoShow': '2026-11-15',
        }));

    expect(_pedidos.map((p) => p.url.path),
        contains('/api/publico/artistas/abc234'));
    final area = tester.widget<AreaDoPublico>(find.byType(AreaDoPublico));
    expect(area.codigoInicial, 'XYZ789');
    expect(
        tester.state<NavigatorState>(find.byType(Navigator)).canPop(), isFalse);
  });

  testWidgets('sem show, mostra o artista e que não há show agora',
      (tester) async {
    // Texto miúdo, como no navegador: o subtítulo não enche o cartão.
    tester.platformDispatcher.textScaleFactorTestValue = .5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _abrirPeloLink(
        tester,
        _api(artista: {
          'nomeArtistico': 'Advair',
          'instagram': '@advair',
          'codigoDoShow': null,
          'dataDoShow': null,
        }));

    expect(find.byType(ArtistaPeloQr), findsOneWidget);
    expect(find.text('Advair'), findsOneWidget);
    expect(find.text('Nenhum show agendado agora'), findsOneWidget);
    expect(find.text('Instagram'), findsOneWidget);
    expect(find.text('WhatsApp'), findsNothing);

    // No palco: o artista num cartão de vidro com luz; contatos em vidro.
    expect(find.byType(FundoNoturno), findsOneWidget);
    final cartao = find.ancestor(
        of: find.text('Advair'), matching: find.byType(CartaoVidro));
    expect(cartao, findsOneWidget);
    expect(find.descendant(of: cartao, matching: find.byType(FeixesDeLuz)),
        findsOneWidget);
    final instagram = tester.widget<OutlinedButton>(find.ancestor(
        of: find.text('Instagram'), matching: find.byType(OutlinedButton)));
    expect(instagram.style, EstiloDeBotao.vidroComLuz);
    // Foto e nome no meio do cartão.
    final meio = tester.getCenter(cartao).dx;
    expect(tester.getCenter(find.byType(CircleAvatar)).dx, closeTo(meio, 1));
    expect(tester.getCenter(find.text('Advair')).dx, closeTo(meio, 1));
  });

  testWidgets('código desconhecido avisa', (tester) async {
    await _abrirPeloLink(tester, _api());

    expect(find.textContaining('QR não encontrado'), findsOneWidget);
    // No palco: fundo noturno e o aviso num cartão com luz.
    expect(find.byType(FundoNoturno), findsOneWidget);
    expect(
        find.ancestor(
            of: find.textContaining('QR não encontrado'),
            matching: find.byType(AvisoNoPalco)),
        findsOneWidget);
  });

  testWidgets('sem internet, avisa e deixa tentar de novo', (tester) async {
    var falhar = true;
    await _abrirPeloLink(
        tester,
        ApiTocaEssa(
          enderecoBase: 'http://teste',
          cliente: MockClient((pedido) async {
            if (falhar) throw http.ClientException('Failed to fetch');
            return http.Response(
                jsonEncode({'nomeArtistico': 'Advair', 'codigoDoShow': null}),
                200,
                headers: _json);
          }),
        ));

    expect(find.text('Sem conexão'), findsOneWidget);
    expect(find.byType(AvisoNoPalco), findsOneWidget);
    falhar = false;
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.text('Advair'), findsOneWidget);
  });
}
