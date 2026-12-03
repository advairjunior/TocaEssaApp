part of 'montar_setlist.dart';

// Chip das esquecidas: fica no lugar do id de um repertório.
const _idDasEsquecidas = '__musicas_esquecidas__';

/// "tocada há 4 meses", "tocada há 1 ano" ou "nunca tocada no app".
String quandoTocou(DateTime? ultimaVez, DateTime hoje) {
  if (ultimaVez == null) return 'nunca tocada no app';
  final meses =
      (hoje.year - ultimaVez.year) * 12 + hoje.month - ultimaVez.month;
  if (meses < 12) return 'tocada há $meses meses';
  final anos = meses ~/ 12;
  return anos == 1 ? 'tocada há 1 ano' : 'tocada há $anos anos';
}

extension _EsquecidasDoAcervo on _MontarSetlistState {
  bool get _vendoEsquecidas => _repertorioId == _idDasEsquecidas;

  /// Músicas do acervo sem tocar há meses, para lembrar de pôr de volta.
  Future<void> _carregarEsquecidas() async {
    try {
      final esquecidas = await widget.api.listarMusicasEsquecidas();
      if (mounted) _atualizar(() => _esquecidas = esquecidas);
    } catch (_) {
      // Sem a lista, o Montar continua só com os repertórios.
    }
  }

  List<(MusicaDoRepertorio, String?)> _esquecidasNoAcervo() {
    final porId = {
      for (final repertorio in _repertorios ?? const <Repertorio>[])
        for (final musica in repertorio.musicas) musica.id: musica,
    };
    final hoje = DateTime.now();
    return [
      for (final esquecida in _esquecidas)
        if (porId[esquecida.musicaId] case final musica?)
          (musica, quandoTocou(esquecida.ultimaVez, hoje)),
    ];
  }
}
