import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/dominio/modelos.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';
import 'package:toca_essa_app/telas/area_do_publico.dart';
import 'package:toca_essa_app/telas/componentes_vidro.dart';

const _perfil = PerfilArtistico(
  id: '22222222-2222-2222-2222-222222222222',
  nomeArtistico: 'Duo Aurora',
  bio: 'Voz e violão.',
);

Future<void> _abrir(WidgetTester tester, {VoidCallback? apoiar}) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: PerfilPublicoArtista(
          perfil: _perfil,
          enderecoFoto: null,
          abrirInstagram: null,
          abrirWhatsapp: null,
          apoiar: apoiar,
          emAba: true,
          copiarCodigo: () {},
          apresentacao: Apresentacao(
            id: '1',
            nome: 'Bar do Zé',
            data: DateTime(2026, 12, 4),
            local: 'Vila Madalena',
            codigo: 'ABC123',
            perfilArtistico: _perfil,
            pedidosAbertos: true,
            status: StatusApresentacao.emAndamento,
            tipo: TipoApresentacao.publica,
          ),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('foto, nome e apresentação num cartão de vidro com luz',
      (tester) async {
    await _abrir(tester);

    final cartao = find.ancestor(
        of: find.text('Duo Aurora'), matching: find.byType(CartaoVidro));
    expect(cartao, findsOneWidget);
    expect(find.descendant(of: cartao, matching: find.text('Voz e violão.')),
        findsOneWidget);
    expect(find.descendant(of: cartao, matching: find.byType(FeixesDeLuz)),
        findsOneWidget);
  });

  testWidgets('o código da apresentação em mono', (tester) async {
    await _abrir(tester);

    expect(tester.widget<Text>(find.text('ABC123')).style?.fontFamily,
        TipografiaTocaEssa.numeros.fontFamily);
  });

  testWidgets('convite ao Pix em vidro com luz, sem degradê rosa',
      (tester) async {
    await _abrir(tester, apoiar: () {});

    final cartao = find.ancestor(
        of: find.text('Gostou do show?'), matching: find.byType(CartaoVidro));
    expect(cartao, findsOneWidget);
    expect(find.descendant(of: cartao, matching: find.byType(FeixesDeLuz)),
        findsOneWidget);
    final coracao = tester.widget<Icon>(find
        .descendant(of: cartao, matching: find.byIcon(Icons.favorite_rounded))
        .first);
    expect(coracao.color, isNot(CoresTocaEssa.rosa));
  });
}
