import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/dominio/modelos.dart';
import 'package:toca_essa_app/telas/cartao_pedido_artista.dart';
import 'package:toca_essa_app/telas/progresso_da_musica.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';

final _agora = DateTime.utc(2026, 12, 5, 22, 10);

Future<void> _mostrar(WidgetTester tester, Widget filho) async {
  await tester.pumpWidget(MaterialApp(
    theme: TemaTocaEssa.escuro,
    home: Scaffold(body: filho),
  ));
}

double _valor(WidgetTester tester) => tester
    .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
    .value!;

const _grupoJson = {
  'pedidoRepresentativoId': 'p1',
  'pedidoIds': ['p1'],
  'apresentacaoId': 'a1',
  'musica': 'Evidências',
  'status': 'TocandoAgora',
  'criadoEm': '2026-12-05T21:00:00Z',
  'tocandoDesde': '2026-12-05T22:08:30Z',
  'quantidadePedidos': 1,
  'solicitantes': ['Bia'],
};

void main() {
  test('pedido e grupo leem a hora em que a música começou', () {
    final grupo = GrupoPedidoMusical.deJson(_grupoJson);

    expect(grupo.tocandoDesde, DateTime.utc(2026, 12, 5, 22, 8, 30));
    expect(grupo.comoPedidoMusical().tocandoDesde, grupo.tocandoDesde);
    expect(PedidoMusical.deJson({..._grupoJson, 'id': 'p1'}).tocandoDesde,
        grupo.tocandoDesde);
  });

  testWidgets('mostra quanto da música já foi e o tempo', (tester) async {
    await _mostrar(
      tester,
      ProgressoDaMusica(
        desde: _agora.subtract(const Duration(seconds: 90)),
        duracao: const Duration(minutes: 3),
        agora: () => _agora,
      ),
    );

    expect(_valor(tester), closeTo(.5, .01));
    expect(find.text('1:30'), findsOneWidget);
    expect(
        tester.widget<Text>(find.text('1:30')).style?.fontFamily, 'GeistMono');
  });

  testWidgets('música que passa do tempo não parece acabada', (tester) async {
    await _mostrar(
      tester,
      ProgressoDaMusica(
        desde: _agora.subtract(const Duration(minutes: 9)),
        duracao: const Duration(minutes: 3),
        agora: () => _agora,
      ),
    );

    expect(_valor(tester), .95);
  });

  testWidgets('o cartão do artista mostra o progresso da música tocando',
      (tester) async {
    await _mostrar(
      tester,
      CartaoGrupoPedidoArtista(
        grupo: GrupoPedidoMusical.deJson(_grupoJson),
        destaque: true,
        alterar: (_) {},
      ),
    );

    expect(find.byType(ProgressoDaMusica), findsOneWidget);
  });

  testWidgets('pedido fora do palco não tem progresso', (tester) async {
    await _mostrar(
      tester,
      CartaoGrupoPedidoArtista(
        grupo: GrupoPedidoMusical.deJson(
            {..._grupoJson, 'status': 'Aceito', 'tocandoDesde': null}),
        alterar: (_) {},
      ),
    );

    expect(find.byType(ProgressoDaMusica), findsNothing);
  });
}
