import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:toca_essa_app/infraestrutura/api_toca_essa.dart';
import 'package:toca_essa_app/telas/sequencia_do_palco.dart';

const _show = '33333333-3333-3333-3333-333333333333';
const _pedidoId = '44444444-4444-4444-4444-444444444444';

Map<String, dynamic> _pedido(String status) => {
      'pedidoRepresentativoId': _pedidoId,
      'pedidoIds': [_pedidoId],
      'apresentacaoId': _show,
      'musica': 'evidencias',
      'artista': 'Chitaozinho',
      'solicitantes': ['Ana'],
      'quantidadePedidos': 1,
      'status': status,
      'criadoEm': '2026-12-18T22:00:00Z',
      'tipo': 'Musica',
    };

Map<String, dynamic> _item({bool tocada = false}) => {
      'id': '77777777-7777-7777-7777-777777777777',
      'apresentacaoId': _show,
      'titulo': 'Evidências',
      'artista': 'Chitãozinho & Xororó',
      'tocada': tocada,
      'ordem': 1,
    };

final _acervo = [
  {
    'id': '55555555-5555-5555-5555-555555555555',
    'artistaId': '22222222-2222-2222-2222-222222222222',
    'nome': 'Sertanejo',
    'musicas': [
      {
        'id': '66666666-6666-6666-6666-666666666666',
        'repertorioId': '55555555-5555-5555-5555-555555555555',
        'titulo': 'Evidências',
        'artista': 'Chitãozinho & Xororó',
        'ordem': 1,
      },
    ],
  },
];

/// Servidor falso do show: setlist com "Evidências", um pedido aceito de
/// "evidencias" marcado a seguir e o acervo com o nome certo.
class _Servidor {
  final marcadas = <String>[];
  final consultas = <Map<String, String>>[];
  final salvas = <Map<String, dynamic>>[];

  late final api = ApiTocaEssa(
    enderecoBase: 'https://tocaessa.test',
    cliente: MockClient(_responder),
  )..definirTokenArtista('token-artista');

  Future<http.Response> _responder(http.Request requisicao) async {
    final caminho = requisicao.url.path;
    if (caminho.endsWith('/tocada')) {
      marcadas.add(caminho);
      return _json(_item(tocada: true));
    }
    if (caminho.endsWith('/status')) return _json(_pedido('TocandoAgora'));
    if (caminho.endsWith('/grupos-pedidos')) return _json([_pedido('Aceito')]);
    if (caminho.endsWith('/setlist')) return _json([_item()]);
    if (caminho.contains('/pedidos-a-seguir')) return _json([_pedidoId]);
    if (caminho == '/api/artista/repertorios') return _json(_acervo);
    if (caminho.endsWith('/cifras/consulta')) {
      consultas.add(requisicao.url.queryParameters);
      return _json(_semCifra);
    }
    if (caminho.endsWith('/cifras/texto')) {
      salvas.add(jsonDecode(requisicao.body) as Map<String, dynamic>);
      return _json(_semCifra);
    }
    return http.Response('{}', 404);
  }

  static const _semCifra = {
    'cifra': null,
    'urlSugerida': null,
    'urlPesquisa': 'https://www.google.com/search?q=cifra',
  };

  static http.Response _json(Object corpo) =>
      http.Response(jsonEncode(corpo), 200,
          headers: {'content-type': 'application/json; charset=utf-8'});
}

Future<SequenciaDoPalco> _carregada(_Servidor servidor) async {
  final sequencia = SequenciaDoPalco(api: servidor.api, apresentacaoId: _show);
  await sequencia.carregar();
  // As cifras são buscadas depois, sem esperar.
  await Future<void>.delayed(Duration.zero);
  return sequencia;
}

void main() {
  test('pedido sem acento conta na música da setlist com acento', () async {
    final sequencia = await _carregada(_Servidor());

    expect(sequencia.pedidosNaFilaDe('Evidências'), 1);
  });

  test('tocar o pedido sem acento marca a música da setlist', () async {
    final servidor = _Servidor();
    final sequencia = await _carregada(servidor);

    await sequencia.comecar(sequencia.proxima!);

    expect(servidor.marcadas, hasLength(1));
  });

  test('pedido a seguir usa o nome do acervo na página e na cifra', () async {
    final servidor = _Servidor();
    final sequencia = await _carregada(servidor);
    final pedido = sequencia.pedidosASeguir.single;
    final pagina = sequencia.paginaDoPedido(pedido);

    expect(pagina.titulo, 'Evidências');
    expect(pagina.artista, 'Chitãozinho & Xororó');
    expect(
        servidor.consultas, everyElement(containsPair('musica', 'Evidências')));

    await sequencia.salvarCifraEmTexto(pagina, 'G\nE ninguém vai');
    expect(servidor.salvas.single['artista'], 'Chitãozinho & Xororó');
  });
}
