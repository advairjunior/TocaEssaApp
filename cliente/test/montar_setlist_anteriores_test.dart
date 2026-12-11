import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:toca_essa_app/dominio/modelos.dart';
import 'package:toca_essa_app/infraestrutura/api_toca_essa.dart';
import 'package:toca_essa_app/telas/montar_setlist.dart';

// Puxar a setlist de um show que já passou para o show de agora.

const _json = {'content-type': 'application/json; charset=utf-8'};

Map<String, Object?> _evento(String id, String nome, String data,
        {String tipo = 'Publica', String status = 'Agendada'}) =>
    {
      'id': id,
      'nome': nome,
      'data': data,
      'local': 'Bar',
      'codigo': id.toUpperCase(),
      'perfilArtistico': {'id': 'pa', 'nomeArtistico': 'Advair'},
      'status': status,
      'tipo': tipo,
    };

Map<String, Object?> _musica(String id, String titulo, int ordem) => {
      'id': id,
      'repertorioId': 'r1',
      'titulo': titulo,
      'artista': null,
      'tom': null,
      'ordem': ordem,
    };

final _repertorios = [
  {
    'id': 'r1',
    'artistaId': 'a',
    'nome': 'Românticas',
    'musicas': [
      _musica('m1', 'Evidências', 1),
      _musica('m2', 'Tempo Perdido', 2),
      _musica('m3', 'Pense em Mim', 3),
      _musica('m4', 'Macarena', 4),
    ],
  },
];

Map<String, Object?> _item(String evento, String titulo, int ordem) => {
      'id': '$evento-$ordem',
      'apresentacaoId': evento,
      'titulo': titulo,
      'artista': null,
      'tom': null,
      'tocada': true,
      'ordem': ordem,
    };

final _eventos = [
  _evento('hoje', 'Show de hoje', '2026-12-20'),
  _evento('ze', 'Bar do Zé', '2026-12-06', status: 'Encerrada'),
  _evento('festa', 'Festa', '2026-11-29', status: 'Encerrada'),
  _evento('futuro', 'Réveillon', '2026-12-31'),
];

final _setlists = {
  // Fora de ordem de propósito: entra pela ordem da setlist.
  'ze': [
    _item('ze', 'Tempo Perdido', 2),
    _item('ze', 'Evidências', 1),
    _item('ze', 'Música da Casa', 3),
  ],
  'festa': [_item('festa', 'Macarena', 1)],
};

ItemDoSetlist _naSetlist(String titulo) => ItemDoSetlist(
    id: 'x', apresentacaoId: 'hoje', titulo: titulo, tocada: false, ordem: 1);

Future<List<http.Request>> _abrir(WidgetTester tester,
    {List<Map<String, Object?>>? eventos,
    List<ItemDoSetlist> naSetlist = const [],
    String atual = 'hoje',
    Vocabulario vocabulario = Vocabulario.musical}) async {
  final requisicoes = <http.Request>[];
  final cliente = MockClient((requisicao) async {
    requisicoes.add(requisicao);
    final caminho = requisicao.url.path;
    if (caminho == '/api/artista/repertorios') {
      return http.Response(jsonEncode(_repertorios), 200, headers: _json);
    }
    if (caminho == '/api/apresentacoes') {
      return http.Response(jsonEncode(eventos ?? _eventos), 200,
          headers: _json);
    }
    final setlist = RegExp(r'^/api/apresentacoes/(\w+)/setlist$')
        .firstMatch(caminho)
        ?.group(1);
    if (requisicao.method == 'GET' && setlist != null) {
      return http.Response(jsonEncode(_setlists[setlist] ?? []), 200,
          headers: _json);
    }
    return http.Response('[]', 200, headers: _json);
  });
  await tester.pumpWidget(MaterialApp(
    home: MontarSetlist(
      api: ApiTocaEssa(cliente: cliente, enderecoBase: 'http://teste')
        ..definirTokenArtista('TOKEN'),
      apresentacaoId: atual,
      naSetlist: naSetlist,
      vocabulario: vocabulario,
    ),
  ));
  await tester.pumpAndSettle();
  return requisicoes;
}

Future<void> _abrirAnteriores(WidgetTester tester) async {
  await tester.tap(find.text('Shows anteriores'));
  await tester.pumpAndSettle();
}

Map<String, Object?> _enviado(List<http.Request> requisicoes, String final_) =>
    jsonDecode(requisicoes
        .singleWhere((r) => r.method == 'POST' && r.url.path.endsWith(final_))
        .body) as Map<String, Object?>;

void main() {
  test('só os que já passaram, do mesmo jeito de evento, mais novo antes', () {
    final todas = [
      ..._eventos,
      _evento('louvor', 'Louvor', '2026-12-01', tipo: 'Louvor'),
      _evento('kara', 'Karaokê', '2026-12-02', tipo: 'Karaoke'),
      _evento('resenha', 'Resenha', '2026-12-10', tipo: 'ResenhaEntreAmigos'),
      _evento('cedo', 'Hoje cedo', '2026-12-20', status: 'Encerrada'),
    ].map(Apresentacao.deJson).toList();

    expect([
      for (final a
          in showsAnteriores(todas, 'hoje', hoje: DateTime(2026, 12, 20)))
        a.id
    ], [
      'cedo',
      'resenha',
      'ze',
      'festa'
    ]);
    expect([
      for (final a
          in showsAnteriores(todas, 'louvor', hoje: DateTime(2026, 12, 20)))
        a.id
    ], []);
  });

  testWidgets('abre no último show com tudo marcado, na ordem da setlist',
      (tester) async {
    final requisicoes = await _abrir(tester);

    await _abrirAnteriores(tester);

    expect(find.text('Bar do Zé · 06/12'), findsOneWidget);
    expect(find.text('Evidências'), findsOneWidget);
    expect(find.text('Tempo Perdido'), findsOneWidget);
    expect(find.textContaining('+2 selecionadas'), findsOneWidget);

    // Tira uma e adiciona o resto.
    await tester.tap(find.text('Tempo Perdido'));
    await tester.pump();
    await tester.tap(find.text('Adicionar à setlist'));
    await tester.pumpAndSettle();
    expect(_enviado(requisicoes, '/setlist/musicas'), {
      'musicaIds': ['m1'],
    });
  });

  testWidgets('a que já está na setlist não vem marcada', (tester) async {
    await _abrir(tester, naSetlist: [_naSetlist('Evidências')]);

    await _abrirAnteriores(tester);

    expect(find.textContaining('+1 selecionada'), findsOneWidget);
  });

  testWidgets('escolhe outro show e a marcação passa para ele', (tester) async {
    final requisicoes = await _abrir(tester);
    await _abrirAnteriores(tester);

    await tester.tap(find.text('Bar do Zé · 06/12'));
    await tester.pumpAndSettle();
    expect(find.text('Réveillon · 31/12'), findsNothing);
    await tester.tap(find.text('Festa · 29/11').last);
    await tester.pumpAndSettle();

    expect(find.text('Macarena'), findsOneWidget);
    expect(find.text('Evidências'), findsNothing);
    await tester.tap(find.text('Adicionar à setlist'));
    await tester.pumpAndSettle();
    expect(_enviado(requisicoes, '/setlist/musicas'), {
      'musicaIds': ['m4'],
    });
  });

  testWidgets('música de fora do acervo entra como avulsa', (tester) async {
    final requisicoes = await _abrir(tester);
    await _abrirAnteriores(tester);

    expect(find.text('Música da Casa'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Adicionar'));
    await tester.pumpAndSettle();

    expect(
        _enviado(requisicoes, '/setlist/avulsa')['titulo'], 'Música da Casa');
  });

  testWidgets('show anterior sem setlist avisa que está vazia',
      (tester) async {
    await _abrir(tester, eventos: [
      _eventos.first,
      _evento('vazio', 'Sem setlist', '2026-12-07', status: 'Encerrada'),
    ]);

    await _abrirAnteriores(tester);

    expect(find.text('Setlist vazia'), findsOneWidget);
  });

  testWidgets('sem show que já passou, não há chip', (tester) async {
    await _abrir(tester, eventos: [_eventos.first, _eventos.last]);

    expect(find.text('Shows anteriores'), findsNothing);
  });

  testWidgets('no louvor puxa dos louvores anteriores', (tester) async {
    await _abrir(tester,
        atual: 'hoje',
        vocabulario: Vocabulario.louvor,
        eventos: [
          _evento('hoje', 'Louvor de domingo', '2026-12-20', tipo: 'Louvor'),
          _evento('ze', 'Louvor passado', '2026-12-06',
              tipo: 'Louvor', status: 'Encerrada'),
        ]);

    await tester.tap(find.text('Louvores anteriores'));
    await tester.pumpAndSettle();

    expect(find.text('Louvor passado · 06/12'), findsOneWidget);
  });
}
