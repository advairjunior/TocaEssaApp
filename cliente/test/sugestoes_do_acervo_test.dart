import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toca_essa_app/dominio/modelos.dart';
import 'package:toca_essa_app/infraestrutura/api_toca_essa.dart';
import 'package:toca_essa_app/telas/area_do_publico.dart';
import 'package:toca_essa_app/telas/componentes_formulario.dart';

import 'apoio/avisos_falsos.dart';

const _apresentacaoJson =
    '{"id":"22222222-2222-2222-2222-222222222222","nome":"Noite Acústica","data":"2026-12-18","local":"Bar","codigo":"A1B2C3","perfilArtistico":{"id":"11111111-1111-1111-1111-111111111111","nomeArtistico":"Duo Aurora","bio":null},"pedidosAbertos":true,"status":"EmAndamento","tipo":"Publica"}';

const _sugestoesJson = '['
    '{"titulo":"Evidências","artista":"Chitãozinho & Xororó"},'
    '{"titulo":"Garçom","artista":"Reginaldo Rossi"},'
    '{"titulo":"Velha Infância","artista":"Tribalistas"}'
    ']';

const _acervo = [
  SugestaoDePedido(titulo: 'Evidências', artista: 'Chitãozinho & Xororó'),
  SugestaoDePedido(titulo: 'Garçom', artista: 'Reginaldo Rossi'),
  SugestaoDePedido(titulo: 'Velha Infância', artista: 'Tribalistas'),
];

Finder _campo(String rotulo) => find.descendant(
      of: find.widgetWithText(CampoTexto, rotulo),
      matching: find.byType(TextField),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('sugere pelo título ou cantor, sem acento, a partir de 2 letras', () {
    expect(sugestoesPara('e', '', _acervo), isEmpty);
    expect(sugestoesPara('evid', '', _acervo).map((s) => s.titulo),
        ['Evidências']);
    expect(sugestoesPara('tribal', '', _acervo).map((s) => s.titulo),
        ['Velha Infância']);
  });

  test('some quando o pedido já está escrito igual ao acervo', () {
    expect(
        sugestoesPara('Evidências', 'Chitãozinho & Xororó', _acervo), isEmpty);
    // Com o título certo e sem cantor, ainda ajuda a completar o cantor.
    expect(sugestoesPara('evidencias', '', _acervo), hasLength(1));
  });

  testWidgets('ao digitar o pedido, a música do acervo completa os campos',
      (tester) async {
    final cliente = MockClient((requisicao) async {
      final caminho = requisicao.url.path;
      if (caminho.endsWith('/sugestoes')) {
        return http.Response(_sugestoesJson, 200,
            headers: {'content-type': 'application/json; charset=utf-8'});
      }
      if (caminho.endsWith('/fila')) return http.Response('[]', 200);
      if (caminho.endsWith('/avisos/chave')) {
        return http.Response('{"chave":"CHAVE"}', 200);
      }
      return http.Response(_apresentacaoJson, 200,
          headers: {'content-type': 'application/json; charset=utf-8'});
    });
    await tester.pumpWidget(MaterialApp(
      home: AreaDoPublico(
        api: ApiTocaEssa(cliente: cliente, enderecoBase: 'http://teste'),
        codigoInicial: 'A1B2C3',
        avisos: AvisosFalsos(suportado: false),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.enterText(_campo('Música'), 'evid');
    await tester.pumpAndSettle();
    final sugestao = find.text('Evidências · Chitãozinho & Xororó');
    await tester.ensureVisible(sugestao);
    await tester.tap(sugestao);
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(_campo('Música')).controller!.text,
        'Evidências');
    expect(tester.widget<TextField>(_campo('Cantor ou banda')).controller!.text,
        'Chitãozinho & Xororó');
    expect(find.text('Evidências · Chitãozinho & Xororó'), findsNothing);
  });
}
