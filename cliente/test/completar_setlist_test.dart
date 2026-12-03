import 'package:flutter_test/flutter_test.dart';
import 'package:toca_essa_app/dominio/completar_setlist.dart';
import 'package:toca_essa_app/dominio/modelos.dart';

MusicaDoRepertorio _musica(String id, String titulo, {String? artista}) =>
    MusicaDoRepertorio(
        id: id, repertorioId: 'r', titulo: titulo, artista: artista, ordem: 1);

List<String> _ids(List<MusicaDoRepertorio> musicas) =>
    [for (final musica in musicas) musica.id];

void main() {
  const tresMinutos = Duration(minutes: 3);

  test('marca na ordem até fechar as horas contratadas', () {
    final escolhidas = completarAteOContrato(
      candidatas: [
        _musica('a', 'A'),
        _musica('b', 'B'),
        _musica('c', 'C'),
        _musica('d', 'D'),
      ],
      musicasJaContadas: 2,
      ritmo: tresMinutos,
      contratada: const Duration(minutes: 12),
    );

    expect(_ids(escolhidas), ['a', 'b']);
  });

  test('pout-pourri conta cada música e fica de fora se não cabe', () {
    final escolhidas = completarAteOContrato(
      candidatas: [
        _musica('a', 'A'),
        _musica('pp', 'Evidências / Página Virada'),
        _musica('b', 'B'),
      ],
      musicasJaContadas: 0,
      ritmo: tresMinutos,
      contratada: const Duration(minutes: 6),
    );

    expect(_ids(escolhidas), ['a', 'b']);
  });

  test('a mesma música em dois repertórios entra uma vez só', () {
    final escolhidas = completarAteOContrato(
      candidatas: [
        _musica('a', 'Evidências', artista: 'Chitãozinho'),
        _musica('b', 'evidencias', artista: 'chitaozinho'),
        _musica('c', 'Tempo Perdido'),
      ],
      musicasJaContadas: 0,
      ritmo: tresMinutos,
      contratada: const Duration(minutes: 9),
    );

    expect(_ids(escolhidas), ['a', 'c']);
  });

  test('setlist que já fecha o contrato não ganha nada', () {
    final escolhidas = completarAteOContrato(
      candidatas: [_musica('a', 'A')],
      musicasJaContadas: 40,
      ritmo: tresMinutos,
      contratada: const Duration(hours: 2),
    );

    expect(escolhidas, isEmpty);
  });
}
