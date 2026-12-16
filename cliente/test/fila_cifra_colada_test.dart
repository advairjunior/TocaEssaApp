import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toca_essa_app/dominio/modelos.dart';
import 'package:toca_essa_app/infraestrutura/api_toca_essa.dart';
import 'package:toca_essa_app/telas/fila_musical_artista.dart';
import 'package:toca_essa_app/telas/leitor_de_cifras.dart';

/// Servidor falso da fila com cifras: [colada] é a cifra colada por
/// título normalizado; guarda as consultas, os salvamentos e as mudanças.
class _Servidor {
  _Servidor({Map<String, String>? colada, this.acervo = const []})
      : colada = {...?colada};

  final Map<String, String> colada;
  final List<({String titulo, String? artista})> acervo;
  final consultas = <Map<String, String>>[];
  final salvas = <Map<String, dynamic>>[];
  final mudancas = <String>[];
  var aberturasExternas = 0;

  late final api = ApiTocaEssa(
    enderecoBase: 'https://tocaessa.test',
    cliente: MockClient(_responder),
  )..definirTokenArtista('token-artista');

  Future<http.Response> _responder(http.Request requisicao) async {
    final caminho = requisicao.url.path;
    if (caminho.endsWith('/grupos-pedidos')) {
      return _json('[${_pedido('Aguardando')}]');
    }
    if (caminho == '/api/artista/repertorios') return _json(_repertorios());
    if (caminho.endsWith('/cifras/consulta')) {
      consultas.add(requisicao.url.queryParameters);
      return _json(_resultado(requisicao.url.queryParameters['musica']!));
    }
    if (caminho.endsWith('/cifras/texto')) {
      final corpo = jsonDecode(requisicao.body) as Map<String, dynamic>;
      salvas.add(corpo);
      colada[_normal(corpo['musica'] as String)] = corpo['texto'] as String;
      return _json(_resultado(corpo['musica'] as String));
    }
    if (requisicao.method == 'PATCH') {
      mudancas.add(requisicao.body);
      return _json(_pedido('TocandoAgora'));
    }
    if (caminho.endsWith('/pedidos-a-seguir') || caminho.endsWith('/setlist')) {
      return _json('[]');
    }
    return http.Response('{}', 404);
  }

  static String _normal(String titulo) => normalizarMusica(titulo);

  String _resultado(String musica) => jsonEncode({
        'cifra': null,
        'urlSugerida': null,
        'urlPesquisa': 'https://www.google.com/search?q=cifra',
        'texto': colada[_normal(musica)],
      });

  String _repertorios() => jsonEncode([
        {
          'id': '55555555-5555-5555-5555-555555555555',
          'artistaId': '22222222-2222-2222-2222-222222222222',
          'nome': 'Sertanejo',
          'musicas': [
            for (final (i, musica) in acervo.indexed)
              {
                'id': '6666666$i-6666-6666-6666-666666666666',
                'repertorioId': '55555555-5555-5555-5555-555555555555',
                'titulo': musica.titulo,
                'artista': musica.artista,
                'ordem': i + 1,
              },
          ],
        },
      ]);

  static http.Response _json(String corpo) => http.Response(corpo, 200,
      headers: {'content-type': 'application/json; charset=utf-8'});
}

String _pedido(String status) => jsonEncode({
      'pedidoRepresentativoId': '44444444-4444-4444-4444-444444444444',
      'pedidoIds': ['44444444-4444-4444-4444-444444444444'],
      'apresentacaoId': '33333333-3333-3333-3333-333333333333',
      'musica': 'evidencias',
      'artista': 'Chitaozinho',
      'solicitantes': ['Ana'],
      'quantidadePedidos': 1,
      'status': status,
      'criadoEm': '2026-09-10T12:00:00Z',
      'tipo': 'Musica',
    });

Future<void> _abrirPendentes(WidgetTester tester, _Servidor servidor) async {
  await tester.pumpWidget(MaterialApp(
    home: FilaMusicalArtista(
      api: servidor.api,
      apresentacao: _apresentacao(),
      abrirUrl: (_) async => servidor.aberturasExternas++,
      prepararAbertura: () {
        servidor.aberturasExternas++;
        return (_) async {};
      },
    ),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Pendentes'));
  await tester.pumpAndSettle();
}

Future<void> _tocarEm(WidgetTester tester, Finder alvo) async {
  await tester.ensureVisible(alvo);
  await tester.tap(alvo);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('pedido com cifra colada abre no leitor do app e Tocar começa',
      (tester) async {
    final servidor = _Servidor(colada: {'evidencias': 'G\nE ninguém vai'});
    await _abrirPendentes(tester, servidor);

    await _tocarEm(tester, find.byTooltip('Abrir cifra'));

    expect(find.byType(LeitorDeCifras), findsOneWidget);
    expect(
        find.textContaining('ninguém vai', findRichText: true), findsWidgets);
    // Sem aba em branco do site: a cifra é do próprio app.
    expect(servidor.aberturasExternas, 0);

    await tester.tap(find.text('Tocar'));
    await tester.pumpAndSettle();
    expect(servidor.mudancas.single, contains('TocandoAgora'));
  });

  testWidgets('pedido que está no acervo busca a cifra pela música cadastrada',
      (tester) async {
    final servidor = _Servidor(
      acervo: [(titulo: 'Evidências', artista: 'Chitãozinho & Xororó')],
      colada: {'evidencias': 'G\nE ninguém vai'},
    );
    await _abrirPendentes(tester, servidor);

    expect(servidor.consultas, isNotEmpty);
    expect(servidor.consultas.last,
        {'musica': 'Evidências', 'artista': 'Chitãozinho & Xororó'});
  });

  testWidgets('sem cifra: o cartão avisa e dá para colar a cifra ali mesmo',
      (tester) async {
    final servidor = _Servidor(
      acervo: [(titulo: 'Evidências', artista: 'Chitãozinho & Xororó')],
    );
    await _abrirPendentes(tester, servidor);
    expect(find.text('Sem cifra'), findsOneWidget);

    await _tocarEm(tester, find.byTooltip('Abrir cifra'));
    await _tocarEm(tester, find.text('Colar cifra'));
    await tester.enterText(find.byType(TextField), 'G\nE ninguém vai');
    await _tocarEm(tester, find.text('Salvar'));

    expect(servidor.salvas.single['musica'], 'Evidências');
    expect(servidor.salvas.single['artista'], 'Chitãozinho & Xororó');
    expect(find.text('Sem cifra'), findsNothing);

    await _tocarEm(tester, find.byTooltip('Abrir cifra'));
    expect(find.byType(LeitorDeCifras), findsOneWidget);
  });
}

Apresentacao _apresentacao() => Apresentacao(
      id: '33333333-3333-3333-3333-333333333333',
      nome: 'Show de sexta',
      data: DateTime(2026, 12, 18),
      local: 'Bar',
      codigo: 'ABC123',
      perfilArtistico: const PerfilArtistico(
        id: '22222222-2222-2222-2222-222222222222',
        nomeArtistico: 'Duo Aurora',
      ),
      pedidosAbertos: true,
      status: StatusApresentacao.emAndamento,
      tipo: TipoApresentacao.publica,
    );
