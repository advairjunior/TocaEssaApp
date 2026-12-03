import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/dominio/salto_de_tom.dart';

void main() {
  test('tons vizinhos no círculo das quintas não avisam', () {
    expect(saltoDeTom('C', 'G'), isNull);
    expect(saltoDeTom('G', 'D'), isNull);
    expect(saltoDeTom('C', 'Am'), isNull); // relativo menor
    expect(saltoDeTom('E', 'C'), isNull); // 4 passos: comum
  });

  test('tom longe no círculo avisa', () {
    expect(saltoDeTom('C', 'F#'), 'C → F#');
    expect(saltoDeTom('G', 'Ab'), 'G → Ab');
    expect(saltoDeTom('Am', 'Bbm'), 'Am → Bbm'); // C → Db
  });

  test('sem tom ou tom que não é nota, não avisa', () {
    expect(saltoDeTom(null, 'F#'), isNull);
    expect(saltoDeTom('C', ''), isNull);
    expect(saltoDeTom('C', 'Original'), isNull);
  });

  test('aceita sustenido, bemol e o que vem depois do tom', () {
    expect(saltoDeTom('Db', 'G (capo 2)'), 'Db → G (capo 2)');
    expect(saltoDeTom('C#m7', 'Em'), isNull); // E → G
  });
}
