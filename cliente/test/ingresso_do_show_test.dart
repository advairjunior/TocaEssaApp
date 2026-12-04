import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';
import 'package:toca_essa_app/telas/componentes_vidro.dart';
import 'package:toca_essa_app/telas/ingresso_do_show.dart';

Future<List<String>> _mostrar(WidgetTester tester,
    {required DateTime data, String? aviso}) async {
  final toques = <String>[];
  await tester.pumpWidget(MaterialApp(
    theme: TemaTocaEssa.escuro,
    home: Scaffold(
      body: Center(
        child: IngressoDoShow(
          data: data,
          hoje: DateTime(2026, 12, 4),
          nome: 'Casamento Ana e Pedro',
          detalhe: 'Espaço Jardim · Pública',
          aviso: aviso,
          tocar: () => toques.add('abriu'),
        ),
      ),
    ),
  ));
  return toques;
}

void main() {
  test('quanto falta para o show, como num ingresso', () {
    final hoje = DateTime(2026, 12, 4, 22, 30);
    expect(contagemAteOShow(DateTime(2026, 12, 4), hoje), 'HOJE');
    expect(contagemAteOShow(DateTime(2026, 12, 5), hoje), 'AMANHÃ');
    expect(contagemAteOShow(DateTime(2026, 12, 10), hoje), 'EM 6 DIAS');
  });

  testWidgets('ingresso de vidro com a data em mono e quanto falta',
      (tester) async {
    final toques = await _mostrar(tester, data: DateTime(2026, 12, 6));

    expect(find.byType(CartaoVidro), findsOneWidget);
    final data = tester.widget<Text>(find.text('DOM · 6 DEZ'));
    expect(data.style?.fontFamily, TipografiaTocaEssa.numeros.fontFamily);
    expect(find.text('Casamento Ana e Pedro'), findsOneWidget);
    expect(find.text('Espaço Jardim · Pública'), findsOneWidget);
    expect(find.text('EM 2 DIAS'), findsOneWidget);
    expect(tester.getSize(find.byType(IngressoDoShow)).width, lessThan(280),
        reason: 'cabe mais de um lado a lado');

    await tester.tap(find.text('Casamento Ana e Pedro'));
    expect(toques, ['abriu']);
  });

  testWidgets('o leitor de tela anuncia o ingresso como botão', (tester) async {
    final semantica = tester.ensureSemantics();
    await _mostrar(tester, data: DateTime(2026, 12, 6));

    expect(tester.getSemantics(find.text('Casamento Ana e Pedro')),
        isSemantics(isButton: true, hasTapAction: true));
    semantica.dispose();
  });

  testWidgets('show esquecido avisa no lugar da contagem', (tester) async {
    await _mostrar(tester, data: DateTime(2026, 10, 28), aviso: 'Já passou');

    expect(find.text('JÁ PASSOU'), findsOneWidget);
    expect(find.textContaining('DIAS'), findsNothing);
  });
}
