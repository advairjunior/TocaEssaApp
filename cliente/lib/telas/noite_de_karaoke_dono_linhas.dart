part of 'noite_de_karaoke_dono.dart';

enum _Correcao { passar, tirar, devolver }

class _ModoDaNoite extends StatelessWidget {
  const _ModoDaNoite({required this.modo, required this.mudar});

  final ModoDasMusicas modo;
  final ValueChanged<ModoDasMusicas>? mudar;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<ModoDasMusicas>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: ModoDasMusicas.livre,
                icon: Icon(Icons.queue_music_rounded),
                label: Text('Livre'),
              ),
              ButtonSegment(
                value: ModoDasMusicas.roleta,
                icon: Icon(Icons.casino_outlined),
                label: Text('Roleta'),
              ),
            ],
            selected: {modo},
            onSelectionChanged: mudar == null
                ? null
                : (escolhido) {
                    if (escolhido.first != modo) mudar!(escolhido.first);
                  },
          ),
          const SizedBox(height: EspacoTocaEssa.pequeno),
          Text(
            modo.descricao,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: CoresTocaEssa.textoSecundario),
          ),
        ],
      );
}

/// De onde a galera escolhe (ou a roleta sorteia) a música.
class _LinhaDaPlaylist extends StatelessWidget {
  const _LinhaDaPlaylist({required this.repertorio, required this.escolher});

  final Repertorio? repertorio;
  final VoidCallback? escolher;

  @override
  Widget build(BuildContext context) {
    final escolhido = repertorio;
    final textos = Theme.of(context).textTheme;
    return CartaoVidro(
      aoTocar: escolher,
      preenchimento: const EdgeInsets.all(EspacoTocaEssa.medio),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0x1ABCB1F1),
              borderRadius: BorderRadius.circular(RaioTocaEssa.campo),
              border: Border.all(color: const Color(0x8CBCB1F1)),
            ),
            child: const Icon(Icons.smart_display_outlined,
                color: CoresTocaEssa.roxoClaro),
          ),
          const SizedBox(width: EspacoTocaEssa.medio),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('PLAYLIST DA NOITE',
                    style: textos.labelSmall?.copyWith(
                        color: CoresTocaEssa.textoSecundario,
                        letterSpacing: 1.2)),
                const SizedBox(height: 2),
                Text(
                  escolhido == null
                      ? 'Colar link do YouTube'
                      : '${escolhido.nome} · ${_quantasMusicas(escolhido)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textos.titleMedium,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: CoresTocaEssa.textoSecundario),
        ],
      ),
    );
  }
}

class _LinhaDaPessoa extends StatelessWidget {
  const _LinhaDaPessoa({
    super.key,
    required this.pessoa,
    required this.posicao,
    required this.corrigir,
    this.proximo = false,
  });

  final PessoaDoKaraoke pessoa;
  final int? posicao;
  final ValueChanged<_Correcao>? corrigir;

  /// Quem canta depois de quem está cantando.
  final bool proximo;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: SizedBox(
          width: 28,
          child: Center(
            child: posicao == null
                ? const Icon(Icons.person_outline_rounded,
                    color: CoresTocaEssa.textoSecundario)
                : Text('$posicaoº',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: CoresTocaEssa.roxoClaro)),
          ),
        ),
        title: Row(
          children: [
            Flexible(child: Text(pessoa.nome, overflow: TextOverflow.ellipsis)),
            if (proximo) ...[
              const SizedBox(width: EspacoTocaEssa.pequeno),
              Text('próximo',
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: CoresTocaEssa.rosa)),
            ],
          ],
        ),
        // A música que a pessoa escolheu para a próxima vez dela.
        subtitle: pessoa.musica == null ? null : Text(pessoa.musica!.titulo),
        trailing: PopupMenuButton<_Correcao>(
          tooltip: 'Opções de ${pessoa.nome}',
          enabled: corrigir != null,
          onSelected: corrigir,
          itemBuilder: (_) => const [
            PopupMenuItem(value: _Correcao.passar, child: Text('Passar a vez')),
            PopupMenuItem(
                value: _Correcao.tirar, child: Text('Tirar da ordem')),
          ],
        ),
      );
}

class _LinhaForaDaOrdem extends StatelessWidget {
  const _LinhaForaDaOrdem({required this.pessoa, required this.devolver});

  final PessoaDoKaraoke pessoa;
  final VoidCallback? devolver;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: const Icon(Icons.person_off_outlined,
            color: CoresTocaEssa.textoSecundario),
        title: Text(pessoa.nome),
        trailing:
            TextButton(onPressed: devolver, child: const Text('Devolver')),
      );
}

/// Quem está cantando e o botão para destravar uma vez esquecida aberta.
class _CantandoAgora extends StatelessWidget {
  const _CantandoAgora({required this.cantando, required this.terminar});

  final CantandoNoKaraoke cantando;
  final VoidCallback? terminar;

  @override
  Widget build(BuildContext context) => GrupoDeLinhas(linhas: [
        ListTile(
          leading: const Icon(Icons.mic_rounded, color: CoresTocaEssa.rosa),
          title: Text(
              'Cantando agora: ${cantando.nome} · ${cantando.musica.titulo}'),
          subtitle: const Text('A vez passa quando o próximo tocar na TV'),
          trailing: TextButton(
              onPressed: terminar, child: const Text('Terminar a vez')),
        ),
      ]);
}
