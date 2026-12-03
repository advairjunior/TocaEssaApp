import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:toca_essa_app/infraestrutura/api_toca_essa.dart';
import 'package:toca_essa_app/infraestrutura/avisos_no_celular.dart';
import 'package:toca_essa_app/telas/avisos_de_pedidos.dart';

import 'apoio/avisos_falsos.dart';

Future<List<http.Request>> _abrir(
    WidgetTester tester, AvisosDoNavegador avisos) async {
  final requisicoes = <http.Request>[];
  final cliente = MockClient((requisicao) async {
    requisicoes.add(requisicao);
    if (requisicao.url.path.endsWith('/avisos/chave')) {
      return http.Response('{"chave":"CHAVE"}', 200);
    }
    return http.Response('', 204);
  });
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: LinhaAvisosDePedidos(
        api: ApiTocaEssa(cliente: cliente, enderecoBase: 'http://teste')
          ..definirTokenArtista('TOKEN'),
        avisos: avisos,
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return requisicoes;
}

bool _ligado(WidgetTester tester) =>
    tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value;

void main() {
  testWidgets('navegador sem avisos: a opção não aparece', (tester) async {
    await _abrir(tester, AvisosFalsos(suportado: false));

    expect(find.text('Avisar pedidos novos'), findsNothing);
  });

  testWidgets('no iPhone sem instalar, diz que precisa instalar',
      (tester) async {
    await _abrir(
        tester, AvisosFalsos(suportado: false, precisaInstalar: true));

    expect(find.text('Avisar pedidos novos'), findsOneWidget);
    expect(find.text('Instale na Tela de Início para receber'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsNothing);
  });

  testWidgets('ligar inscreve o celular no servidor', (tester) async {
    final avisos = AvisosFalsos();
    final requisicoes = await _abrir(tester, avisos);
    expect(_ligado(tester), isFalse);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    expect(avisos.chaveUsada, 'CHAVE');
    final inscricao = requisicoes.singleWhere((r) => r.method == 'PUT');
    expect(inscricao.url.path, '/api/artista/avisos');
    expect(inscricao.headers['Authorization'], 'Bearer TOKEN');
    expect(jsonDecode(inscricao.body)['endpoint'], celularFalso.endpoint);
    expect(_ligado(tester), isTrue);
  });

  testWidgets('permissão negada não liga e explica', (tester) async {
    final requisicoes = await _abrir(tester, AvisosFalsos(aceita: false));

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    expect(_ligado(tester), isFalse);
    expect(requisicoes.where((r) => r.method == 'PUT'), isEmpty);
    expect(find.textContaining('bloqueados'), findsOneWidget);
  });

  testWidgets('já inscrito: abre ligado e confirma com o servidor',
      (tester) async {
    final requisicoes = await _abrir(tester, AvisosFalsos(inscrito: true));

    expect(_ligado(tester), isTrue);
    expect(requisicoes.where((r) => r.method == 'PUT'), hasLength(1));
  });

  testWidgets('desligar cancela no servidor e no navegador', (tester) async {
    final avisos = AvisosFalsos(inscrito: true);
    final requisicoes = await _abrir(tester, avisos);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    final cancelamento = requisicoes.singleWhere((r) => r.method == 'DELETE');
    expect(cancelamento.url.queryParameters['endereco'], celularFalso.endpoint);
    expect(avisos.inscrito, isFalse);
    expect(_ligado(tester), isFalse);
  });
}
