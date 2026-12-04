part of 'painel_do_artista.dart';

class _AbasApresentacoes extends StatelessWidget {
  const _AbasApresentacoes({
    required this.selecionada,
    required this.apresentacoes,
    required this.selecionar,
  });

  final _FiltroApresentacoes selecionada;
  final List<Apresentacao> apresentacoes;
  final ValueChanged<_FiltroApresentacoes> selecionar;

  int _quantidade(StatusApresentacao status) =>
      apresentacoes.where((item) => item.status == status).length;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Flexible(
            child: AbaDeTexto(
              rotulo: 'Próximas',
              quantidade: _quantidade(StatusApresentacao.agendada),
              selecionada: selecionada == _FiltroApresentacoes.proximas,
              tocar: () => selecionar(_FiltroApresentacoes.proximas),
            ),
          ),
          const SizedBox(width: EspacoTocaEssa.base),
          Flexible(
            child: AbaDeTexto(
              rotulo: 'Histórico',
              quantidade: _quantidade(StatusApresentacao.encerrada),
              selecionada: selecionada == _FiltroApresentacoes.historico,
              tocar: () => selecionar(_FiltroApresentacoes.historico),
            ),
          ),
        ],
      );
}

class _ListaApresentacoes extends StatelessWidget {
  const _ListaApresentacoes({
    required this.apresentacoes,
    required this.jaPassou,
    required this.abrir,
  });

  final List<Apresentacao> apresentacoes;
  // Agendada com data passada: o artista esqueceu de encerrar.
  final bool Function(Apresentacao) jaPassou;
  final ValueChanged<Apresentacao> abrir;

  @override
  Widget build(BuildContext context) => GrupoDeLinhas(
        recuoDivisoria: 84,
        linhas: [
          for (final apresentacao in apresentacoes)
            LinhaComData(
              data: apresentacao.data,
              titulo: apresentacao.nome,
              aviso: jaPassou(apresentacao) ? 'Já passou' : null,
              subtitulo:
                  '${apresentacao.local} · ${apresentacao.tipo.rotuloCurto}',
              tocar: () => abrir(apresentacao),
            ),
        ],
      );
}

/// Próximos shows lado a lado, como ingressos; desliza para o lado.
class _CarrosselDeIngressos extends StatelessWidget {
  const _CarrosselDeIngressos({
    required this.apresentacoes,
    required this.jaPassou,
    required this.abrir,
  });

  final List<Apresentacao> apresentacoes;
  final bool Function(Apresentacao) jaPassou;
  final ValueChanged<Apresentacao> abrir;

  @override
  Widget build(BuildContext context) {
    final hoje = DateTime.now();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (indice, apresentacao) in apresentacoes.indexed) ...[
              if (indice > 0) const SizedBox(width: EspacoTocaEssa.medio),
              IngressoDoShow(
                data: apresentacao.data,
                hoje: hoje,
                nome: apresentacao.nome,
                detalhe:
                    '${apresentacao.local} · ${apresentacao.tipo.rotuloCurto}',
                aviso: jaPassou(apresentacao) ? 'Já passou' : null,
                tocar: () => abrir(apresentacao),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Resumo dos repertórios, que formam o acervo de onde saem as setlists, e,
/// com música no acervo, o atalho para tocar sem show.
class _LinhaDoAcervo extends StatelessWidget {
  const _LinhaDoAcervo({
    required this.repertorios,
    required this.abrir,
    required this.tocar,
  });

  final List<Repertorio>? repertorios;
  final VoidCallback abrir;
  final VoidCallback tocar;

  bool get _temMusica =>
      (repertorios ?? const <Repertorio>[]).any((r) => r.musicas.isNotEmpty);

  String get _resumo {
    final lista = repertorios ?? const [];
    if (lista.isEmpty) return 'Monte seu acervo de músicas';
    final musicas = lista.fold<int>(
        0, (soma, repertorio) => soma + repertorio.musicas.length);
    return [
      lista.length == 1 ? '1 repertório' : '${lista.length} repertórios',
      musicas == 1 ? '1 música' : '$musicas músicas',
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _bloco(context, Icons.queue_music_rounded,
                  'Meus repertórios', _resumo, abrir),
            ),
            if (_temMusica) ...[
              const SizedBox(width: EspacoTocaEssa.medio),
              Expanded(
                child: _bloco(
                    context,
                    Icons.play_arrow_rounded,
                    'Tocar e ensaiar',
                    'Qualquer música, sem criar show',
                    tocar),
              ),
            ],
          ],
        ),
      );

  /// Bloco de vidro: o ícone num círculo, o título e o detalhe embaixo.
  Widget _bloco(BuildContext context, IconData icone, String titulo,
      String detalhe, VoidCallback aoTocar) {
    final texto = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      child: CartaoVidro(
        aoTocar: aoTocar,
        raio: 22,
        preenchimento: const EdgeInsets.all(EspacoTocaEssa.base),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0x14BCB1F1),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x40BCB1F1)),
              ),
              child: Icon(icone, size: 20, color: CoresTocaEssa.roxoClaro),
            ),
            const SizedBox(height: EspacoTocaEssa.medio),
            Text(titulo, style: texto.titleMedium),
            const SizedBox(height: 2),
            Text(detalhe,
                style: texto.bodySmall
                    ?.copyWith(color: CoresTocaEssa.textoSecundario)),
          ],
        ),
      ),
    );
  }
}
