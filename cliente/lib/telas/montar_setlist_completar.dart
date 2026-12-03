part of 'montar_setlist.dart';

/// "Completar até 3h": marca o que falta para fechar as horas contratadas,
/// primeiro as pedidas para este show e depois os repertórios na ordem.
/// Só marca; o artista confere e toca em Adicionar.
extension _CompletarSetlist on _MontarSetlistState {
  bool _jaMarcada(MusicaDoRepertorio musica) =>
      _estaNaSetlist(musica) ||
      _selecionadas.any((escolhida) => mesmaMusica(escolhida.titulo,
          escolhida.artista, musica.titulo, musica.artista));

  List<MusicaDoRepertorio> _candidatasParaCompletar() => [
        for (final (musica, _) in _pedidasNoAcervo()) musica,
        for (final repertorio in _repertorios ?? const <Repertorio>[])
          ...repertorio.musicas,
      ].where((musica) => !_jaMarcada(musica)).toList();

  List<MusicaDoRepertorio> _paraCompletar(int musicasContadas) {
    final relogio = _relogio;
    final minutos = relogio?.duracaoContratadaMinutos;
    if (relogio == null || minutos == null) return const [];
    return completarAteOContrato(
      candidatas: _candidatasParaCompletar(),
      musicasJaContadas: musicasContadas,
      ritmo: relogio.ritmoAntesDeMedir,
      contratada: Duration(minutes: minutos),
    );
  }

  /// Nulo sem horas contratadas ou quando nada mais cabe.
  Widget? _botaoDeCompletar(int musicasContadas) {
    final faltam = _paraCompletar(musicasContadas);
    if (faltam.isEmpty) return null;
    final contratada =
        escreverDuracaoContratada(_relogio!.duracaoContratadaMinutos!);
    return TextButton.icon(
      onPressed: () => _atualizar(() => _selecionadas.addAll(faltam)),
      icon: const Icon(Icons.auto_awesome_rounded),
      label: Text('Completar até $contratada'),
    );
  }
}
