import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:toca_essa_app/infraestrutura/api_toca_essa.dart';
import 'package:toca_essa_app/infraestrutura/link_publico.dart';
import 'package:toca_essa_app/telas/componentes_vidro.dart';
import 'package:toca_essa_app/telas/meu_qr_fixo.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';

import 'apoio/topo_transparente.dart';

const _json = {'content-type': 'application/json; charset=utf-8'};

void main() {
  late List<http.Request> pedidos;
  String? compartilhado;

  Future<void> abrir(WidgetTester tester) async {
    pedidos = [];
    compartilhado = null;
    final api = ApiTocaEssa(
      enderecoBase: 'http://teste',
      cliente: MockClient((pedido) async {
        pedidos.add(pedido);
        return http.Response(jsonEncode({'codigo': 'ABC234'}), 200,
            headers: _json);
      }),
    )..definirTokenArtista('tk');
    await tester.pumpWidget(MaterialApp(
      theme: TemaTocaEssa.escuro,
      home: MeuQrFixo(
        api: api,
        compartilhar: (titulo, link) async {
          compartilhado = link;
          return true;
        },
      ),
    ));
    await tester.pumpAndSettle();
  }

  test('o link curto do QR fixo usa /a/', () {
    expect(linkDoArtista('ABC234'), endsWith('/a/ABC234'));
    expect(linkDoArtista('ABC234'), isNot(contains('#')));
  });

  testWidgets('mostra o QR e o link do código fixo da conta', (tester) async {
    await abrir(tester);

    expect(pedidos.single.url.path, '/api/artista/codigo-fixo');
    expect(pedidos.single.headers['Authorization'], 'Bearer tk');
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text(linkDoArtista('ABC234')), findsOneWidget);
  });

  testWidgets('no palco: QR num cartão de vidro com luz e link em mono',
      (tester) async {
    await abrir(tester);

    expect(find.byType(FundoNoturno), findsOneWidget);
    esperarTopoTransparente(tester);
    final cartao = find.ancestor(
        of: find.byType(QrImageView), matching: find.byType(CartaoVidro));
    expect(cartao, findsOneWidget);
    expect(find.descendant(of: cartao, matching: find.byType(FeixesDeLuz)),
        findsOneWidget);
    final link = tester.widget<SelectableText>(
        find.widgetWithText(SelectableText, linkDoArtista('ABC234')));
    expect(link.style?.fontFamily, 'GeistMono');
    // O QR fica no meio do cartão.
    final centroDoCartao = tester.getCenter(cartao).dx;
    expect(tester.getCenter(find.byType(QrImageView)).dx,
        moreOrLessEquals(centroDoCartao, epsilon: 1));
  });

  testWidgets('compartilhar manda o link do QR fixo', (tester) async {
    await abrir(tester);

    await tester.tap(find.text('Compartilhar'));
    await tester.pumpAndSettle();

    expect(compartilhado, linkDoArtista('ABC234'));
  });
}
