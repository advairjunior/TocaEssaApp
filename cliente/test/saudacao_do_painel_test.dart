import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';
import 'package:toca_essa_app/telas/saudacao_do_painel.dart';

void main() {
  test('a saudação acompanha a hora do dia', () {
    expect(saudacaoDoMomento(DateTime(2026, 12, 4, 4, 59)), 'Boa noite');
    expect(saudacaoDoMomento(DateTime(2026, 12, 4, 5)), 'Bom dia');
    expect(saudacaoDoMomento(DateTime(2026, 12, 4, 11, 59)), 'Bom dia');
    expect(saudacaoDoMomento(DateTime(2026, 12, 4, 12)), 'Boa tarde');
    expect(saudacaoDoMomento(DateTime(2026, 12, 4, 17, 59)), 'Boa tarde');
    expect(saudacaoDoMomento(DateTime(2026, 12, 4, 18)), 'Boa noite');
  });

  test('a data do dia vem curta, como num ingresso', () {
    expect(dataCurtaDoDia(DateTime(2026, 12, 4)), 'SEX · 4 DEZ');
    expect(dataCurtaDoDia(DateTime(2026, 12, 6)), 'DOM · 6 DEZ');
    expect(dataCurtaDoDia(DateTime(2026, 9, 5)), 'SÁB · 5 SET');
  });

  testWidgets('data em mono por cima, o nome em serifa', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: TemaTocaEssa.escuro,
      home: Scaffold(
        body: SaudacaoDoPainel(
            nome: 'Lucas', agora: DateTime(2026, 12, 4, 21, 30)),
      ),
    ));

    final data = tester.widget<Text>(find.text('SEX · 4 DEZ'));
    expect(data.style?.fontFamily, TipografiaTocaEssa.numeros.fontFamily);
    final saudacao = tester.widget<Text>(find.text('Boa noite, Lucas'));
    final partes = <TextSpan>[];
    saudacao.textSpan!.visitChildren((parte) {
      partes.add(parte as TextSpan);
      return true;
    });
    final nome = partes.singleWhere((parte) => parte.text == 'Lucas');
    expect(nome.style?.fontFamily, TipografiaTocaEssa.serifa.fontFamily);
  });
}
