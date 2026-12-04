import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toca_essa_app/infraestrutura/api_toca_essa.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';
import 'package:toca_essa_app/telas/area_do_publico.dart';
import 'package:toca_essa_app/telas/capa_gerada.dart';
import 'package:toca_essa_app/telas/componentes_ao_vivo.dart';
import 'package:toca_essa_app/telas/componentes_vidro.dart';
import 'package:toca_essa_app/telas/componentes_formulario.dart';

import 'apoio/avisos_falsos.dart';

const _apresentacaoJson =
    '{"id":"22222222-2222-2222-2222-222222222222","nome":"Noite Acústica","data":"2026-09-03","local":"Café Central","codigo":"A1B2C3","perfilArtistico":{"id":"11111111-1111-1111-1111-111111111111","nomeArtistico":"Duo Aurora","bio":null},"pedidosAbertos":true,"status":"EmAndamento","tipo":"Publica"}';

Finder campo(String rotulo) => find.descendant(
      of: find.widgetWithText(CampoTexto, rotulo),
      matching: find.byType(TextField),
    );

Future<List<http.Request>> _abrirArea(WidgetTester tester,
    {String status = 'EmAndamento',
    AvisosFalsos? avisos,
    String fila = '[]'}) async {
  final requisicoes = <http.Request>[];
  final cliente = MockClient((requisicao) async {
    requisicoes.add(requisicao);
    if (requisicao.url.path.endsWith('/avisos/chave')) {
      return http.Response('{"chave":"CHAVE"}', 200);
    }
    if (requisicao.url.path.endsWith('/avisos')) {
      return http.Response('', 204);
    }
    if (requisicao.url.path.endsWith('/fila')) {
      return http.Response(fila, 200,
          headers: {'content-type': 'application/json; charset=utf-8'});
    }
    if (requisicao.method == 'POST' &&
        requisicao.url.path.endsWith('/pedidos')) {
      return http.Response(
        '{"id":"33333333-3333-3333-3333-333333333333","apresentacaoId":"22222222-2222-2222-2222-222222222222","musica":"Evidências","artista":null,"nomeSolicitante":null,"status":"Aguardando","posicao":null,"criadoEm":"2026-09-03T20:00:00Z"}',
        201,
      );
    }
    return http.Response(
        _apresentacaoJson.replaceFirst('"EmAndamento"', '"$status"'), 200);
  });
  await tester.pumpWidget(MaterialApp(
    home: AreaDoPublico(
      api: ApiTocaEssa(cliente: cliente, enderecoBase: 'http://teste'),
      codigoInicial: 'A1B2C3',
      avisos: avisos ?? AvisosFalsos(suportado: false),
    ),
  ));
  await tester.pumpAndSettle();
  return requisicoes;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('topo mostra o artista e o show em vez de um título genérico',
      (tester) async {
    await _abrirArea(tester);

    expect(find.text('Área do Público'), findsNothing);
    final topo = find.byType(AppBar);
    expect(
      find.descendant(of: topo, matching: find.text('Duo Aurora')),
      findsOneWidget,
    );
    expect(
      find.descendant(
          of: topo, matching: find.textContaining('Noite Acústica')),
      findsOneWidget,
    );
  });

  testWidgets('antes, durante e depois do show oferece enviar vídeo ou foto',
      (tester) async {
    for (final status in ['Agendada', 'EmAndamento', 'Encerrada']) {
      await tester.pumpWidget(const SizedBox());
      await _abrirArea(tester, status: status);
      expect(find.text('Enviar'), findsOneWidget, reason: status);
    }
  });

  testWidgets('o que está tocando aparece antes do pedido e leva à fila',
      (tester) async {
    await _abrirArea(tester,
        fila: '[{"id":"30000000-0000-0000-0000-000000000001",'
            '"apresentacaoId":"22222222-2222-2222-2222-222222222222",'
            '"musica":"Tempo Perdido","status":"TocandoAgora",'
            '"criadoEm":"2026-09-03T20:00:00Z"}]');

    double topo(Finder alvo) => tester.getTopLeft(alvo).dy;
    expect(find.text('Tempo Perdido'), findsOneWidget);
    expect(find.byType(EqualizadorAoVivo), findsOneWidget);
    expect(
        find.ancestor(
            of: find.text('Tempo Perdido'), matching: find.byType(CartaoVidro)),
        findsOneWidget);
    expect(find.byType(FeixesDeLuz), findsOneWidget);
    // Como num player: a capa do disco ao lado do nome.
    expect(find.byType(CapaGerada), findsOneWidget);
    expect(tester.getCenter(find.byType(CapaGerada)).dx,
        lessThan(tester.getTopLeft(find.text('Tempo Perdido')).dx));
    expect(topo(find.text('Tempo Perdido')),
        lessThan(topo(find.text('O que você quer ouvir?'))));

    await tester.tap(find.text('Tempo Perdido'));
    await tester.pumpAndSettle();
    expect(find.text('Pedido pelo público'), findsOneWidget);
  });

  testWidgets('o pedido vem antes dos stories', (tester) async {
    await _abrirArea(tester);

    expect(tester.getTopLeft(find.text('O que você quer ouvir?')).dy,
        lessThan(tester.getTopLeft(find.text('Enviar')).dy));
  });

  testWidgets('show agendado convida a pedir antes, com a data',
      (tester) async {
    await _abrirArea(tester, status: 'Agendada');

    expect(find.text('O show é em 03/09 · peça já a sua'), findsOneWidget);
    expect(find.text('O que você quer ouvir?'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await _abrirArea(tester);

    expect(find.textContaining('peça já a sua'), findsNothing);
  });

  testWidgets('pedir usa pergunta direta, campos leves e sem card',
      (tester) async {
    await _abrirArea(tester);

    expect(find.text('O que você quer ouvir?'), findsOneWidget);
    // A palavra do desejo em serifa itálica, como nas referências.
    final pergunta = tester.widget<Text>(find.text('O que você quer ouvir?'));
    final destaque = (pergunta.textSpan! as TextSpan)
        .children!
        .whereType<TextSpan>()
        .firstWhere((parte) => parte.text == 'ouvir');
    expect(destaque.style?.fontFamily, 'InstrumentSerif');
    expect(find.byType(Card), findsNothing);
    expect(campo('Música'), findsOneWidget);
    expect(campo('Cantor ou banda'), findsOneWidget);
    expect(campo('Seu nome'), findsOneWidget);

    await tester.tap(find.text('Alô'));
    await tester.pumpAndSettle();
    expect(find.text('Mande um alô'), findsOneWidget);
    expect(campo('Para quem é o alô?'), findsOneWidget);
    expect(campo('Música'), findsNothing);
  });

  testWidgets('enviar é o botão redondo de lavanda dentro do campo da música',
      (tester) async {
    await _abrirArea(tester);

    final enviar = find.byTooltip('Enviar pedido');
    expect(
        find.descendant(
            of: find.widgetWithText(CampoTexto, 'Música'), matching: enviar),
        findsOneWidget);
    expect(find.text('Enviar pedido'), findsNothing,
        reason: 'sem o botão largo no fim do formulário');
    final tamanho = tester.getSize(enviar);
    expect(tamanho.width, tamanho.height);
    expect(tamanho.width, greaterThanOrEqualTo(40));
    // A pílula garante a altura (e não a fonte): o botão de 48 cabe com
    // folga, em qualquer navegador.
    expect(
        tester
            .widget<TextField>(campo('Música'))
            .decoration
            ?.constraints
            ?.minHeight,
        greaterThanOrEqualTo(56));
    // O nome vem antes do pedido: enviar é o último passo.
    expect(tester.getTopLeft(campo('Seu nome')).dy,
        lessThan(tester.getTopLeft(campo('Música')).dy));
    // O campo do pedido é uma pílula.
    final borda = tester
        .widget<TextField>(campo('Música'))
        .decoration
        ?.enabledBorder as OutlineInputBorder?;
    expect(borda?.borderRadius, BorderRadius.circular(RaioTocaEssa.pilula));
  });

  testWidgets('no alô, o envio fica no campo de quem recebe', (tester) async {
    await _abrirArea(tester);
    await tester.tap(find.text('Alô'));
    await tester.pumpAndSettle();

    expect(
        find.descendant(
            of: find.widgetWithText(CampoTexto, 'Para quem é o alô?'),
            matching: find.byTooltip('Enviar alô')),
        findsOneWidget);
  });

  testWidgets('nome lembrado vira uma linha "Pedindo como", com trocar',
      (tester) async {
    SharedPreferences.setMockInitialValues({'nome_do_publico': 'Ana'});
    final requisicoes = await _abrirArea(tester);

    expect(find.text('Pedindo como Ana'), findsOneWidget);
    expect(campo('Seu nome'), findsNothing);

    // Pede direto, sem digitar o nome de novo.
    await tester.enterText(campo('Música'), 'Evidências');
    await tester.tap(find.byTooltip('Enviar pedido'));
    await tester.pumpAndSettle();
    final envio = requisicoes.singleWhere(
        (r) => r.method == 'POST' && r.url.path.endsWith('/pedidos'));
    expect(envio.body, contains('"nomeSolicitante":"Ana"'));

    await tester.tap(find.text('Trocar'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(campo('Seu nome')).controller?.text, 'Ana');
  });

  testWidgets('as mais pedidas da fila viram chips que preenchem o pedido',
      (tester) async {
    await _abrirArea(tester,
        fila: '[{"id":"30000000-0000-0000-0000-000000000002",'
            '"apresentacaoId":"22222222-2222-2222-2222-222222222222",'
            '"musica":"Evidências","artista":"Chitãozinho & Xororó",'
            '"status":"Aguardando","quantidadePedidos":2,'
            '"criadoEm":"2026-09-03T20:00:00Z"}]');

    final chip = find.text('Evidências ×2');
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(campo('Música')).controller?.text,
        'Evidências');
    expect(tester.widget<TextField>(campo('Cantor ou banda')).controller?.text,
        'Chitãozinho & Xororó');
  });

  testWidgets('pedido digitado é enviado ao artista', (tester) async {
    final requisicoes = await _abrirArea(tester);

    await tester.enterText(campo('Música'), 'Evidências');
    await tester.enterText(campo('Seu nome'), 'Rui');
    final enviar = find.byTooltip('Enviar pedido');
    await tester.ensureVisible(enviar);
    await tester.tap(enviar);
    await tester.pumpAndSettle();

    final envio = requisicoes
        .where((r) => r.method == 'POST' && r.url.path.endsWith('/pedidos'))
        .single;
    expect(envio.url.path, '/api/publico/apresentacoes/A1B2C3/pedidos');
    expect(envio.body, contains('"musica":"Evidências"'));
    expect(envio.body, contains('"nomeSolicitante":"Rui"'));
  });

  Future<void> enviarPedido(WidgetTester tester) async {
    await tester.enterText(campo('Música'), 'Evidências');
    await tester.enterText(campo('Seu nome'), 'Rui');
    final enviar = find.byTooltip('Enviar pedido');
    await tester.ensureVisible(enviar);
    await tester.tap(enviar);
    await tester.pumpAndSettle();
  }

  testWidgets('depois do pedido, oferece avisar quando tocar', (tester) async {
    final avisos = AvisosFalsos();
    final requisicoes = await _abrirArea(tester, avisos: avisos);
    await enviarPedido(tester);

    await tester.tap(find.text('Me avisar quando tocar'));
    await tester.pumpAndSettle();

    expect(avisos.chaveUsada, 'CHAVE');
    final inscricao = requisicoes.singleWhere(
        (r) => r.method == 'POST' && r.url.path.endsWith('/avisos'));
    expect(inscricao.url.path,
        '/api/publico/pedidos/33333333-3333-3333-3333-333333333333/avisos');
    expect(find.text('Combinado: avisamos quando tocar.'), findsOneWidget);
  });

  testWidgets('navegador sem avisos não oferece avisar', (tester) async {
    await _abrirArea(tester);
    await enviarPedido(tester);

    expect(find.text('Me avisar quando tocar'), findsNothing);
  });

  testWidgets('sem nome o pedido não sai', (tester) async {
    final requisicoes = await _abrirArea(tester);

    expect(tester.widget<TextField>(campo('Seu nome')).decoration?.hintText,
        isNot('Opcional'));
    await tester.enterText(campo('Música'), 'Evidências');
    await tester.enterText(campo('Seu nome'), 'a');
    final enviar = find.byTooltip('Enviar pedido');
    await tester.ensureVisible(enviar);
    await tester.tap(enviar);
    await tester.pumpAndSettle();

    expect(find.text('Informe seu nome.'), findsOneWidget);
    expect(
        requisicoes.where(
            (r) => r.method == 'POST' && r.url.path.endsWith('/pedidos')),
        isEmpty);
  });

  testWidgets('alô sem nome também não sai', (tester) async {
    final requisicoes = await _abrirArea(tester);

    await tester.tap(find.text('Alô'));
    await tester.pumpAndSettle();
    await tester.enterText(campo('Para quem é o alô?'), 'Bia');
    final enviar = find.byTooltip('Enviar alô');
    await tester.ensureVisible(enviar);
    await tester.tap(enviar);
    await tester.pumpAndSettle();

    expect(find.text('Informe seu nome.'), findsOneWidget);
    expect(
        requisicoes.where(
            (r) => r.method == 'POST' && r.url.path.endsWith('/pedidos')),
        isEmpty);
  });

  testWidgets('pedir cabe em celular de 360px', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(360, 740) * 3;
    await _abrirArea(tester);

    expect(tester.takeException(), isNull);
  });
}
