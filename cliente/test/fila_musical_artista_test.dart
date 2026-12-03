import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:toca_essa_app/dominio/modelos.dart';
import 'package:toca_essa_app/infraestrutura/api_toca_essa.dart';
import 'package:toca_essa_app/telas/fila_musical_artista.dart';
import 'package:toca_essa_app/telas/componentes_trilho.dart';
import 'package:toca_essa_app/telas/palco_do_show.dart';
import 'package:toca_essa_app/telas/pilha_de_pendentes.dart';

import 'apoio/pedidos_a_seguir_falsos.dart';

Future<void> _abrirComSequencia(
    WidgetTester tester, List<String> noServidor) async {
  final api = ApiTocaEssa(
    enderecoBase: 'https://tocaessa.test',
    cliente: MockClient((requisicao) async =>
        responderPedidosASeguir(requisicao, noServidor) ??
        http.Response(_pedidosJson, 200)),
  )..definirTokenArtista('token-artista');
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: FilaMusicalArtista(
        api: api,
        apresentacao: _apresentacao(),
        incorporada: true,
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('pendentes em pilha: um por vez, o resto espera atrás',
      (tester) async {
    String pendente(int n) =>
        '{"pedidoRepresentativoId":"20000000-0000-0000-0000-00000000000$n",'
        '"pedidoIds":["20000000-0000-0000-0000-00000000000$n"],'
        '"apresentacaoId":"33333333-3333-3333-3333-333333333333",'
        '"musica":"Pendente $n","solicitantes":["Ana"],'
        '"quantidadePedidos":1,"status":"Aguardando",'
        '"criadoEm":"2026-09-10T12:0$n:00Z","tipo":"Musica"}';
    final json = '[${pendente(1)},${pendente(2)},${pendente(3)}]';
    final api = ApiTocaEssa(
      enderecoBase: 'https://tocaessa.test',
      cliente: MockClient((requisicao) async => requisicao.method == 'PATCH'
          ? http.Response('{}', 200)
          : http.Response(json, 200)),
    )..definirTokenArtista('token-artista');
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: FilaMusicalArtista(
            api: api, apresentacao: _apresentacao(), incorporada: true),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pendentes'));
    await tester.pumpAndSettle();

    expect(find.byType(PilhaDePendentes), findsOneWidget);
    expect(find.text('Pendente 1'), findsOneWidget);
    expect(find.text('Pendente 2'), findsNothing);
    expect(find.textContaining('+2 na pilha'), findsOneWidget);

    await tester.drag(find.text('Pendente 1'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Pendente 1'), findsNothing);
    expect(find.text('Pendente 2'), findsOneWidget);
    expect(find.textContaining('+1 na pilha'), findsOneWidget);
  });

  testWidgets('a música tocando vira o palco, com a próxima da fila',
      (tester) async {
    final alteracoes = <String>[];
    final json = _pedidosJson
        .replaceAll('Música finalizada', 'No palco agora')
        .replaceAll('"status":"Finalizado"', '"status":"TocandoAgora"');
    final api = ApiTocaEssa(
      enderecoBase: 'https://tocaessa.test',
      cliente: MockClient((requisicao) async {
        if (requisicao.method == 'PATCH') {
          alteracoes.add(requisicao.body);
          return http.Response('{}', 200);
        }
        return http.Response(json, 200);
      }),
    )..definirTokenArtista('token-artista');
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: FilaMusicalArtista(
            api: api, apresentacao: _apresentacao(), incorporada: true),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(PalcoDoShow), findsOneWidget);
    expect(find.text('No palco agora'), findsOneWidget);
    expect(find.text('Próxima: Música na fila'), findsOneWidget);

    await tester.tap(find.byTooltip('Finalizar música'));
    await tester.pumpAndSettle();
    expect(alteracoes.single, contains('Finalizado'));
  });

  testWidgets('separa pendentes fila e historico sem empilhar os pedidos',
      (tester) async {
    final api = ApiTocaEssa(
      enderecoBase: 'https://tocaessa.test',
      cliente: MockClient((_) async => http.Response(_pedidosJson, 200)),
    )..definirTokenArtista('token-artista');

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: FilaMusicalArtista(
          api: api,
          apresentacao: _apresentacao(),
          incorporada: true,
        ),
      ),
    ));
    await tester.pumpAndSettle();

    // Incorporada no painel, o título e o status já ficam na barra superior.
    expect(find.text('Resenha de teste'), findsNothing);
    expect(find.text('Ao vivo'), findsNothing);
    expect(find.byType(SegmentedButton<int>), findsNothing);
    expect(find.text('Pendentes'), findsOneWidget);
    expect(find.text('Fila'), findsOneWidget);
    expect(find.text('Histórico'), findsOneWidget);
    // O status repetido sai das seções; só o histórico precisa dele.
    expect(find.text('Aceito'), findsNothing);
    expect(find.text('Música na fila'), findsOneWidget);
    expect(find.text('Pedido pendente'), findsNothing);
    expect(find.text('Música finalizada'), findsNothing);

    await tester.tap(find.text('Pendentes'));
    await tester.pumpAndSettle();
    expect(find.text('Pedido pendente'), findsOneWidget);
    expect(find.text('Música na fila'), findsNothing);
    // Pendentes em cartão compacto: as recusas ficam em Mais opções.
    expect(find.byTooltip('Mais opções'), findsOneWidget);

    await tester.tap(find.text('Histórico'));
    await tester.pumpAndSettle();
    expect(find.text('Música finalizada'), findsOneWidget);
    expect(find.text('Finalizado'), findsOneWidget);
    expect(find.text('Pedido pendente'), findsNothing);
  });

  testWidgets('pedido aceito pode ser marcado para tocar a seguir',
      (tester) async {
    final noServidor = <String>[];
    await _abrirComSequencia(tester, noServidor);

    await tester.tap(find.text('Tocar a seguir'));
    await tester.pumpAndSettle();

    expect(find.text('Tirar da sequência'), findsOneWidget);
    expect(noServidor, ['10000000-0000-0000-0000-000000000002']);

    await tester.tap(find.text('Tirar da sequência'));
    await tester.pumpAndSettle();

    expect(find.text('Tocar a seguir'), findsOneWidget);
    expect(noServidor, isEmpty);
  });

  testWidgets('marcação feita em outro aparelho aparece sem reabrir a fila',
      (tester) async {
    final noServidor = <String>[];
    await _abrirComSequencia(tester, noServidor);
    expect(find.text('Tirar da sequência'), findsNothing);

    noServidor.add('10000000-0000-0000-0000-000000000002');
    // O tempo real avisa na hora; a conferência de reserva é por minuto.
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(find.text('Tirar da sequência'), findsNothing);

    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(find.text('Tirar da sequência'), findsOneWidget);
  });

  testWidgets('a busca da fila ignora acento, como a da setlist',
      (tester) async {
    await _abrirComSequencia(tester, []);

    await tester.enterText(find.byType(TextField), 'musica na');
    await tester.pumpAndSettle();

    expect(find.text('Música na fila'), findsOneWidget);
  });

  testWidgets('abas da fila não quebram o texto em celular de 360px',
      (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(360, 740) * 3;
    final api = ApiTocaEssa(
      enderecoBase: 'https://tocaessa.test',
      cliente: MockClient((_) async => http.Response(_pedidosJson, 200)),
    )..definirTokenArtista('token-artista');

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: FilaMusicalArtista(
          api: api,
          apresentacao: _apresentacao(),
          incorporada: true,
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(TrilhoDeAbas), findsOneWidget);
    // Uma linha só: antes "Pendentes 1" virava "Pendent / es 1".
    final altura = tester.getSize(find.text('Pendentes')).height;
    final linha = tester.getSize(find.text('Fila')).height;
    expect(altura, linha);
  });
}

Apresentacao _apresentacao() => Apresentacao(
      id: '33333333-3333-3333-3333-333333333333',
      nome: 'Resenha de teste',
      data: DateTime(2026, 9, 10),
      local: 'Casa',
      codigo: 'ABC123',
      perfilArtistico: const PerfilArtistico(
        id: '22222222-2222-2222-2222-222222222222',
        nomeArtistico: 'Duo Aurora',
      ),
      pedidosAbertos: true,
      status: StatusApresentacao.emAndamento,
      tipo: TipoApresentacao.resenhaEntreAmigos,
    );

const _pedidosJson = '''
[
  {
    "pedidoRepresentativoId":"10000000-0000-0000-0000-000000000001",
    "pedidoIds":["10000000-0000-0000-0000-000000000001"],
    "apresentacaoId":"33333333-3333-3333-3333-333333333333",
    "musica":"Pedido pendente",
    "artista":"Artista A",
    "solicitantes":["Ana"],
    "quantidadePedidos":1,
    "status":"Aguardando",
    "criadoEm":"2026-09-10T12:00:00Z",
    "tipo":"Musica"
  },
  {
    "pedidoRepresentativoId":"10000000-0000-0000-0000-000000000002",
    "pedidoIds":["10000000-0000-0000-0000-000000000002"],
    "apresentacaoId":"33333333-3333-3333-3333-333333333333",
    "musica":"Música na fila",
    "artista":"Artista B",
    "solicitantes":["Bia"],
    "quantidadePedidos":1,
    "status":"Aceito",
    "posicao":1,
    "criadoEm":"2026-09-10T12:01:00Z",
    "tipo":"Musica"
  },
  {
    "pedidoRepresentativoId":"10000000-0000-0000-0000-000000000003",
    "pedidoIds":["10000000-0000-0000-0000-000000000003"],
    "apresentacaoId":"33333333-3333-3333-3333-333333333333",
    "musica":"Música finalizada",
    "artista":"Artista C",
    "solicitantes":["Caio"],
    "quantidadePedidos":1,
    "status":"Finalizado",
    "criadoEm":"2026-09-10T12:02:00Z",
    "tipo":"Musica"
  }
]
''';
