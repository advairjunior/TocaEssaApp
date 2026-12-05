import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/dominio/modelos.dart';
import 'package:toca_essa_app/telas/componentes_vidro.dart';
import 'package:toca_essa_app/telas/retrospectiva_do_ano.dart';

EncontroDoPublico _encontro(
  String artista, {
  int pedidos = 0,
  int tocadas = 0,
  Map<String, int> musicas = const {},
  List<String> companhia = const [],
}) =>
    EncontroDoPublico(
      apresentacao: Apresentacao(
        id: artista,
        nome: 'Noite com $artista',
        data: DateTime(2026, 5, 1),
        local: 'Bar',
        codigo: 'ABC',
        perfilArtistico: PerfilArtistico(id: artista, nomeArtistico: artista),
        pedidosAbertos: false,
        status: StatusApresentacao.encerrada,
        tipo: TipoApresentacao.resenhaEntreAmigos,
      ),
      pedidos: pedidos,
      pedidosTocados: tocadas,
      minhasMusicas: [
        for (final MapEntry(:key, :value) in musicas.entries)
          MusicaMaisPedida(musica: key, quantidade: value)
      ],
      companhia: [
        for (final nome in companhia)
          PessoaDoEncontro(publicoId: nome, nome: nome)
      ],
    );

final _encontros = [
  _encontro('Duo',
      pedidos: 3,
      tocadas: 2,
      musicas: {'Evidências': 2, 'Garota': 1},
      companhia: ['Bia', 'Caio']),
  _encontro('Léo',
      pedidos: 2,
      tocadas: 1,
      musicas: {'evidências': 1, 'Trem-bala': 1},
      companhia: ['Bia']),
  _encontro('Duo'),
];

void main() {
  test('resumo do ano soma noites e elege música, parceria e artistas', () {
    final resumo = ResumoDoAno.de(_encontros);

    expect(resumo.encontros, 3);
    expect(resumo.pedidos, 5);
    expect(resumo.tocadas, 3);
    expect(resumo.musicaDoAno?.toLowerCase(), 'evidências');
    expect(resumo.parceriaDoAno, 'Bia');
    expect(resumo.artistas, ['Duo', 'Léo']);
  });

  test('ano sem pedidos nem companhia não inventa destaques', () {
    final resumo = ResumoDoAno.de([_encontro('Duo')]);

    expect(resumo.musicaDoAno, isNull);
    expect(resumo.parceriaDoAno, isNull);
  });

  testWidgets('cartão do ano mostra os destaques e oferece salvar a imagem',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    // Aberta por cima da lista de resenhas, como no app.
    final navegador = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
        MaterialApp(navigatorKey: navegador, home: const Scaffold()));
    navegador.currentState!.push(MaterialPageRoute<void>(
      builder: (_) =>
          RetrospectivaDoAno(ano: 2026, nome: 'Ana', encontros: _encontros),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Meu 2026'), findsWidgets);
    // Tela de story: o cartão ocupa a tela, sem barra de app.
    expect(find.byType(AppBar), findsNothing);
    expect(find.byTooltip('Voltar'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('MÚSICA DO ANO'), findsOneWidget);
    expect(find.text('PARCERIA DO ANO'), findsOneWidget);
    expect(find.text('Bia'), findsOneWidget);
    expect(find.text('Duo · Léo'), findsOneWidget);
    expect(find.text('Compartilhar imagem'), findsOneWidget);

    // No palco: fundo noturno, luz no cartão, ano em serifa e números em mono.
    expect(find.byType(FundoNoturno), findsOneWidget);
    expect(find.byType(FeixesDeLuz), findsOneWidget);
    expect(find.byIcon(Icons.graphic_eq_rounded), findsNothing);
    final titulo = tester.widget<RichText>(find
        .descendant(
            of: find.byWidgetPredicate(
                (w) => w is Text && w.textSpan?.toPlainText() == 'Meu 2026'),
            matching: find.byType(RichText))
        .first);
    String? familiaDoAno;
    titulo.text.visitChildren((span) {
      if (span is TextSpan && span.text == '2026') {
        familiaDoAno = span.style?.fontFamily;
      }
      return true;
    });
    expect(familiaDoAno, 'InstrumentSerif');
    final numero = tester.widget<Text>(find
        .descendant(
            of: find.byType(RetrospectivaDoAno), matching: find.text('5'))
        .first);
    expect(numero.style?.fontFamily, 'GeistMono');
  });
}
