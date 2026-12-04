import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A tela do fundo de palco deixa a luz subir por trás do topo: sem a faixa
/// preta da barra de cima.
void esperarTopoTransparente(WidgetTester tester) {
  final barra = find.byType(AppBar).last;
  final andaime = tester.widget<Scaffold>(
      find.ancestor(of: barra, matching: find.byType(Scaffold)).first);
  expect(andaime.extendBodyBehindAppBar, isTrue);
  expect(tester.widget<AppBar>(barra).backgroundColor, Colors.transparent);
}
