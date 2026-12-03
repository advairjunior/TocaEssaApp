import 'modelos.dart';

/// "Completar até 3h" do Montar setlist: marca músicas das candidatas, na
/// ordem em que vêm (o Montar põe as pedidas para este show primeiro), até
/// a setlist fechar as horas contratadas no ritmo do artista. Pout-pourri
/// conta cada música e fica de fora se não cabe; a mesma música em dois
/// repertórios entra uma vez só. Só marca: o artista confere antes.
List<MusicaDoRepertorio> completarAteOContrato({
  required Iterable<MusicaDoRepertorio> candidatas,
  required int musicasJaContadas,
  required Duration ritmo,
  required Duration contratada,
}) {
  final cabem = ritmo <= Duration.zero ? 0 : contratada.inSeconds ~/ ritmo.inSeconds;
  var contadas = musicasJaContadas;
  final escolhidas = <MusicaDoRepertorio>[];
  for (final musica in candidatas) {
    final vale = musicasNoTitulo(musica.titulo);
    if (contadas + vale > cabem || _jaEscolhida(escolhidas, musica)) continue;
    escolhidas.add(musica);
    contadas += vale;
  }
  return escolhidas;
}

bool _jaEscolhida(List<MusicaDoRepertorio> escolhidas, MusicaDoRepertorio musica) =>
    escolhidas.any((escolhida) => mesmaMusica(
        escolhida.titulo, escolhida.artista, musica.titulo, musica.artista));
