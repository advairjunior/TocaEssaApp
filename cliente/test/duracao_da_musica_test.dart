import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/dominio/modelos.dart';

final _inicio = DateTime.utc(2026, 12, 3, 21);

RelogioDoShow _relogio({
  String? iniciadaEm,
  int comecadas = 0,
  int? ritmoMedio,
}) =>
    RelogioDoShow.deJson({
      'duracaoContratadaMinutos': 180,
      'iniciadaEm': iniciadaEm,
      'musicasComecadas': comecadas,
      'agora': _inicio.add(const Duration(minutes: 40)).toIso8601String(),
      'ritmoMedioSegundos': ritmoMedio,
    }, recebidoEm: _inicio.add(const Duration(minutes: 40)));

void main() {
  test('sem histórico e sem show medido, não sabe quanto dura', () {
    expect(_relogio().duracaoDeUmaMusica(_inicio), isNull);
  });

  test('antes de medir no show, vale o ritmo médio do artista', () {
    final relogio = _relogio(
        iniciadaEm: _inicio.toIso8601String(), comecadas: 2, ritmoMedio: 250);
    expect(relogio.duracaoDeUmaMusica(_inicio), const Duration(seconds: 250));
  });

  test('medido no show, vale o ritmo desta noite', () {
    final relogio = _relogio(
        iniciadaEm: _inicio.toIso8601String(), comecadas: 10, ritmoMedio: 250);
    expect(
      relogio.duracaoDeUmaMusica(_inicio.add(const Duration(minutes: 40))),
      const Duration(minutes: 4),
    );
  });
}
