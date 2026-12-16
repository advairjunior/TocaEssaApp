import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:toca_essa_app/dominio/modelos.dart';
import 'package:toca_essa_app/infraestrutura/api_toca_essa.dart';
import 'package:toca_essa_app/telas/montar_setlist.dart';

const _show = 'aaaaaaaa-0000-0000-0000-000000000001';

Map<String, Object?> _musica(String id, String repertorio, String titulo,
        {String? artista, int ordem = 1}) =>
    {
      'id': id,
      'repertorioId': repertorio,
      'titulo': titulo,
      'artista': artista,
      'tom': null,
      'ordem': ordem,
    };

final _repertorios = [
  {
    'id': 'r1',
    'artistaId': 'a',
    'nome': 'Românticas',
    'musicas': [
      _musica('m1', 'r1', 'Evidências', artista: 'Chitãozinho', ordem: 1),
      _musica('m2', 'r1', 'Tempo Perdido', ordem: 2),
      _musica('m3', 'r1', 'Pense em Mim', ordem: 3),
    ],
  },
  {
    'id': 'r2',
    'artistaId': 'a',
    'nome': 'Animadas',
    'musicas': [
      _musica('m4', 'r2', 'Macarena', ordem: 1),
      _musica('m5', 'r2', 'evidencias', ordem: 2),
    ],
  },
];

ItemDoSetlist _item(String id, String titulo, {String? artista}) =>
    ItemDoSetlist(
      id: id,
      apresentacaoId: _show,
      titulo: titulo,
      artista: artista,
      tocada: false,
      ordem: 1,
    );

Map<String, Object?> _relogio({int? duracao}) => {
      'duracaoContratadaMinutos': duracao,
      'intervaloPausaRelogio': false,
      'iniciadaEm': null,
      'emIntervaloDesde': null,
      'segundosEmIntervalo': 0,
      'musicasComecadas': 0,
      'musicasRestantes': 0,
      'agora': '2026-12-12T21:00:00Z',
    };

Future<List<http.Request>> _abrir(
  WidgetTester tester, {
  List<ItemDoSetlist> naSetlist = const [],
  int? duracao,
  Vocabulario vocabulario = Vocabulario.musical,
  List<Map<String, Object?>> pedidos = const [],
  List<Map<String, Object?>> esquecidas = const [],
  List<Map<String, Object?>>? repertorios,
}) async {
  final requisicoes = <http.Request>[];
  final cliente = MockClient((requisicao) async {
    requisicoes.add(requisicao);
    final caminho = requisicao.url.path;
    if (caminho.endsWith('/repertorios')) {
      return http.Response(jsonEncode(repertorios ?? _repertorios), 200,
          headers: {'content-type': 'application/json; charset=utf-8'});
    }
    if (requisicao.method == 'GET' && caminho.endsWith('/pedidos')) {
      return http.Response(jsonEncode(pedidos), 200,
          headers: {'content-type': 'application/json; charset=utf-8'});
    }
    if (caminho.endsWith('/musicas-esquecidas')) {
      return http.Response(jsonEncode(esquecidas), 200,
          headers: {'content-type': 'application/json; charset=utf-8'});
    }
    if (caminho.endsWith('/relogio')) {
      return http.Response(jsonEncode(_relogio(duracao: duracao)), 200);
    }
    return http.Response('[]', 200);
  });
  await tester.pumpWidget(MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => MontarSetlist(
              api: ApiTocaEssa(cliente: cliente, enderecoBase: 'http://teste')
                ..definirTokenArtista('TOKEN'),
              apresentacaoId: _show,
              naSetlist: naSetlist,
              vocabulario: vocabulario,
            ),
          )),
          child: const Text('Abrir'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('Abrir'));
  await tester.pumpAndSettle();
  return requisicoes;
}

http.Request _post(List<http.Request> requisicoes, String final_) => requisicoes
    .singleWhere((r) => r.method == 'POST' && r.url.path.endsWith(final_));

Map<String, Object?> _pedido(String id, String musica,
        {int quantidade = 1,
        String status = 'Aguardando',
        String tipo = 'Musica'}) =>
    {
      'id': id,
      'apresentacaoId': _show,
      'musica': musica,
      'status': status,
      'tipo': tipo,
      'quantidadePedidos': quantidade,
      'criadoEm': '2026-11-03T20:00:00Z',
    };

void main() {
  testWidgets('todos os repertórios aparecem inteiros no celular de 360px',
      (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(360, 740) * 3;
    const nomes = [
      'Românticas Suaves',
      'Sertanejo Raiz',
      'Pagode dos Anos 90',
      'MPB de Barzinho',
      'Animadas para Dançar',
      'Rock Nacional',
    ];
    await _abrir(
      tester,
      pedidos: [for (var i = 1; i <= 7; i++) _pedido('p$i', 'Pedida $i')],
      repertorios: [
        for (final (i, nome) in nomes.indexed)
          {
            'id': 'r$i',
            'artistaId': 'a',
            'nome': nome,
            'musicas': [_musica('m$i', 'r$i', 'Música $i')],
          },
      ],
    );

    // Antes, numa linha só que rola para o lado, os últimos ficavam fora da
    // tela, e no computador não dá para arrastar com o mouse.
    for (final nome in ['Pedidas para este show (7)', ...nomes]) {
      final chip = tester.getRect(find.widgetWithText(ChoiceChip, nome));
      expect(chip.left, greaterThanOrEqualTo(0), reason: nome);
      expect(chip.right, lessThanOrEqualTo(360), reason: nome);
    }
  });

  group('músicas esquecidas', esquecidasNoMontar);

  group('pedidas para este show', () {
    final pedidos = [
      _pedido('p1', 'Garçom', quantidade: 2),
      _pedido('p2', 'Evidências', quantidade: 3),
      _pedido('p3', 'Para a Carla', tipo: 'Alo'),
      _pedido('p4', 'Macarena', status: 'CanceladoPeloPublico'),
    ];

    testWidgets('abrem primeiro, mais pedidas antes, sem alô nem cancelado',
        (tester) async {
      await _abrir(tester, pedidos: pedidos);

      expect(find.text('Pedidas para este show (2)'), findsOneWidget);
      expect(tester.getTopLeft(find.text('Evidências')).dy,
          lessThan(tester.getTopLeft(find.text('Garçom')).dy));
      expect(find.text('Chitãozinho · 3 pedidos'), findsOneWidget);
      expect(find.text('Para a Carla'), findsNothing);
      expect(find.text('Macarena'), findsNothing);
      expect(find.text('Tempo Perdido'), findsNothing);
    });

    testWidgets('a do acervo é marcada e entra com as outras', (tester) async {
      final requisicoes = await _abrir(tester, pedidos: pedidos);

      await tester.tap(find.text('Evidências'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Adicionar à setlist'));
      await tester.pumpAndSettle();

      final corpo = jsonDecode(_post(requisicoes, '/setlist/musicas').body)
          as Map<String, dynamic>;
      expect(corpo['musicaIds'], ['m1']);
    });

    testWidgets('a de fora do acervo entra como avulsa', (tester) async {
      final requisicoes = await _abrir(tester, pedidos: pedidos);

      expect(find.text('2 pedidos · fora do acervo'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Adicionar'));
      await tester.pumpAndSettle();

      final corpo = jsonDecode(_post(requisicoes, '/setlist/avulsa').body)
          as Map<String, dynamic>;
      expect(corpo['titulo'], 'Garçom');
    });

    testWidgets('sem pedidos, o chip não aparece', (tester) async {
      await _abrir(tester);

      expect(find.textContaining('Pedidas para este show'), findsNothing);
      expect(find.text('Tempo Perdido'), findsOneWidget);
    });
  });

  testWidgets('navega entre os repertórios do acervo', (tester) async {
    await _abrir(tester);

    expect(find.text('Românticas'), findsOneWidget);
    expect(find.text('Animadas'), findsOneWidget);
    expect(find.text('Tempo Perdido'), findsOneWidget);
    expect(find.text('Macarena'), findsNothing);

    await tester.tap(find.text('Animadas'));
    await tester.pumpAndSettle();

    expect(find.text('Macarena'), findsOneWidget);
    expect(find.text('Tempo Perdido'), findsNothing);
  });

  testWidgets('escolhe músicas de repertórios diferentes e adiciona no fim',
      (tester) async {
    final requisicoes = await _abrir(tester);

    await tester.tap(find.text('Pense em Mim'));
    await tester.tap(find.text('Tempo Perdido'));
    await tester.tap(find.text('Animadas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Macarena'));
    await tester.pumpAndSettle();
    expect(find.textContaining('+3 selecionadas'), findsOneWidget);

    await tester.tap(find.text('Adicionar à setlist'));
    await tester.pumpAndSettle();

    expect(jsonDecode(_post(requisicoes, '/setlist/musicas').body), {
      'musicaIds': ['m3', 'm2', 'm4']
    });
    expect(find.text('Abrir'), findsOneWidget);
  });

  testWidgets('selecionar todas pula o que já está na setlist', (tester) async {
    final requisicoes = await _abrir(tester, naSetlist: [
      _item('i1', 'EVIDENCIAS'),
    ]);

    expect(find.text('na setlist'), findsOneWidget);
    await tester.tap(find.text('Selecionar todas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Animadas'));
    await tester.pumpAndSettle();
    // A mesma música em outro repertório também conta como já escolhida.
    expect(find.text('na setlist'), findsOneWidget);
    await tester.tap(find.text('Adicionar à setlist'));
    await tester.pumpAndSettle();

    expect(jsonDecode(_post(requisicoes, '/setlist/musicas').body), {
      'musicaIds': ['m2', 'm3']
    });
  });

  testWidgets('busca encontra a música em todo o acervo', (tester) async {
    await _abrir(tester);

    await tester.enterText(find.byType(TextField).first, 'maca');
    await tester.pumpAndSettle();

    expect(find.text('Macarena'), findsOneWidget);
    expect(find.text('Tempo Perdido'), findsNothing);
    expect(find.text('Animadas'), findsWidgets);
  });

  testWidgets('rodapé mostra a duração estimada e as horas contratadas',
      (tester) async {
    await _abrir(tester,
        naSetlist: [for (var i = 0; i < 10; i++) _item('i$i', 'Música $i')],
        duracao: 240);

    await tester.tap(find.text('Tempo Perdido'));
    await tester.tap(find.text('Pense em Mim'));
    await tester.pumpAndSettle();

    expect(find.text('+2 selecionadas · 12 músicas ≈ 36 min'), findsOneWidget);
    expect(
        find.text('contratado 4h → faltam ~3h24 de músicas'), findsOneWidget);
  });

  testWidgets('rodapé conta o tempo de cada música do pout-pourri',
      (tester) async {
    await _abrir(tester,
        naSetlist: [_item('i1', 'Evidências / Página Virada')], duracao: 240);

    await tester.tap(find.text('Tempo Perdido'));
    await tester.pumpAndSettle();

    expect(find.text('+1 selecionada · 2 músicas ≈ 9 min'), findsOneWidget);
  });

  testWidgets('música avulsa entra na setlist e pode ficar no acervo',
      (tester) async {
    final requisicoes = await _abrir(tester);

    await tester.tap(find.text('Música avulsa'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextField, 'Título'), 'Hino da empresa');
    await tester.enterText(
        find.widgetWithText(TextField, 'Cantor ou banda'), 'Coral');
    await tester.tap(find.text('Animadas').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adicionar'));
    await tester.pumpAndSettle();

    expect(jsonDecode(_post(requisicoes, '/setlist/avulsa').body), {
      'titulo': 'Hino da empresa',
      'artista': 'Coral',
      'tom': null,
      'repertorioId': 'r2',
    });
    expect(find.text('Hino da empresa entrou na setlist.'), findsOneWidget);
  });

  testWidgets('montar setlist cabe em celular de 360px', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(360, 740) * 3;

    await _abrir(tester, duracao: 240);
    await tester.tap(find.text('Tempo Perdido'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  group('completar até as horas contratadas', () {
    Future<List<Object?>> completarEAdicionar(
        WidgetTester tester, List<http.Request> requisicoes) async {
      await tester.tap(find.text('Completar até 9 min'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Adicionar à setlist'));
      await tester.pumpAndSettle();
      final corpo = jsonDecode(_post(requisicoes, '/setlist/musicas').body)
          as Map<String, dynamic>;
      return corpo['musicaIds'] as List<Object?>;
    }

    testWidgets('marca as pedidas primeiro e depois os repertórios',
        (tester) async {
      final requisicoes = await _abrir(tester,
          duracao: 9, pedidos: [_pedido('p1', 'Macarena')]);

      expect(
          await completarEAdicionar(tester, requisicoes), ['m4', 'm1', 'm2']);
    });

    testWidgets('não repete o que já está na setlist', (tester) async {
      final requisicoes = await _abrir(tester,
          duracao: 9, naSetlist: [_item('i1', 'Evidências')]);

      expect(await completarEAdicionar(tester, requisicoes), ['m2', 'm3']);
    });

    testWidgets('some sem horas contratadas ou com a setlist cheia',
        (tester) async {
      await _abrir(tester);
      expect(find.textContaining('Completar até'), findsNothing);
    });

    testWidgets('some com a setlist que já fecha o contrato', (tester) async {
      await _abrir(tester, duracao: 6, naSetlist: [
        _item('i1', 'Evidências'),
        _item('i2', 'Tempo Perdido'),
      ]);
      expect(find.textContaining('Completar até'), findsNothing);
    });
  });

  testWidgets('no louvor monta a lista de hinos', (tester) async {
    await _abrir(tester, vocabulario: Vocabulario.louvor);

    expect(find.text('Montar lista de hinos'), findsOneWidget);
    expect(find.text('Adicionar à lista de hinos'), findsOneWidget);
    await tester.tap(find.text('Hino avulso'));
    await tester.pumpAndSettle();

    expect(find.text('Hino avulso'), findsNWidgets(2));
    expect(find.text('Só nesta lista de hinos'), findsOneWidget);
  });
}

void esquecidasNoMontar() {
  test('quando tocou: meses ou nunca', () {
    final hoje = DateTime(2026, 12, 3);
    expect(quandoTocou(DateTime(2026, 8, 1), hoje), 'tocada há 4 meses');
    expect(quandoTocou(DateTime(2025, 11, 1), hoje), 'tocada há 1 ano');
    expect(quandoTocou(DateTime(2024, 1, 1), hoje), 'tocada há 2 anos');
    expect(quandoTocou(null, hoje), 'nunca tocada no app');
  });

  testWidgets('sem esquecidas, não há chip', (tester) async {
    await _abrir(tester);

    expect(find.textContaining('Esquecidas'), findsNothing);
  });

  testWidgets('chip mostra as esquecidas do acervo para marcar',
      (tester) async {
    final requisicoes = await _abrir(tester, esquecidas: [
      {'musicaId': 'm4', 'titulo': 'Macarena', 'ultimaVez': null},
      {'musicaId': 'm2', 'titulo': 'Tempo Perdido', 'ultimaVez': '2026-06-01'},
    ]);

    await tester.tap(find.text('Esquecidas (2)'));
    await tester.pumpAndSettle();

    expect(find.text('Macarena'), findsOneWidget);
    expect(find.text('nunca tocada no app'), findsOneWidget);
    expect(find.text('Tempo Perdido'), findsOneWidget);
    expect(find.textContaining('tocada há'), findsOneWidget);
    expect(find.text('Evidências'), findsNothing);

    await tester.tap(find.text('Macarena'));
    await tester.pump();
    await tester.tap(find.text('Adicionar à setlist'));
    await tester.pumpAndSettle();
    expect(jsonDecode(_post(requisicoes, '/setlist/musicas').body), {
      'musicaIds': ['m4'],
    });
  });
}
