import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/tema/tema_toca_essa.dart';
import 'package:toca_essa_app/telas/componentes_formulario.dart';

const _opcoes = [
  OpcaoSeletor(
      valor: 1,
      titulo: 'Pública',
      descricao: 'Qualquer pessoa entra.',
      icone: Icons.public_rounded),
  OpcaoSeletor(
      valor: 2,
      titulo: 'Resenha',
      descricao: 'Entre amigos.',
      icone: Icons.celebration_rounded),
  OpcaoSeletor(
      valor: 3,
      titulo: 'Louvor',
      descricao: 'Hinos.',
      icone: Icons.church_rounded),
  OpcaoSeletor(
      valor: 4,
      titulo: 'Karaokê',
      descricao: 'Ordem sorteada.',
      icone: Icons.mic_external_on_rounded),
];

void main() {
  testWidgets('quatro opções em grade 2×2, largas o bastante para o título',
      (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: SeletorOpcoes<int>(
              opcoes: _opcoes, selecionado: 1, aoSelecionar: (_) {}),
        ),
      ),
    ));

    final publica = tester.getRect(find.text('Pública'));
    final resenha = tester.getRect(find.text('Resenha'));
    final louvor = tester.getRect(find.text('Louvor'));
    // Resenha ao lado da Pública; Louvor na linha de baixo.
    expect(resenha.top, publica.top);
    expect(louvor.top, greaterThan(publica.bottom));
    expect(louvor.left, publica.left);
    // Antes, em quatro colunas, cada cartão tinha uns 70 px de texto.
    final cartao = tester.getSize(find
        .ancestor(of: find.text('Pública'), matching: find.byType(InkWell))
        .first);
    expect(cartao.width, greaterThan(150));
  });

  testWidgets('campo de data é vidro como os outros campos', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: CampoData(
            rotulo: 'Data', data: DateTime(2026, 12, 4), tocar: () {}),
      ),
    ));

    final fundo = tester.widget<Material>(find
        .descendant(of: find.byType(CampoData), matching: find.byType(Material))
        .first);
    final forma = fundo.shape as RoundedRectangleBorder;
    expect(forma.side.color, CoresTocaEssa.bordaVidro);
    expect(fundo.color, const Color(0x0AFFFFFF));
  });
}
