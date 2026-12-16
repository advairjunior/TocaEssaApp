part of 'area_do_publico.dart';

extension _FormularioPedidoPublico on _AreaDoPublicoState {
  Widget _construirFormularioPedido(
    Apresentacao apresentacao,
    BuildContext context,
  ) {
    final ehAlo = _tipoPedido == TipoPedido.alo;
    final ehResenha = apresentacao.tipo == TipoApresentacao.resenhaEntreAmigos;
    final texto = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A palavra do desejo em serifa itálica, como nas referências.
        Text.rich(
          TextSpan(children: [
            TextSpan(text: ehAlo ? 'Mande um ' : 'O que você quer '),
            TextSpan(
              text: ehAlo ? 'alô' : 'ouvir',
              style: TipografiaTocaEssa.serifa.copyWith(
                  fontSize: (texto.headlineMedium?.fontSize ?? 30) * 1.15),
            ),
            if (!ehAlo) const TextSpan(text: '?'),
          ]),
          style: texto.headlineMedium,
        ),
        const SizedBox(height: EspacoTocaEssa.mini),
        Text(
          ehAlo
              ? 'O artista anuncia seu recado no palco.'
              : _subtituloDoPedido(apresentacao),
          style:
              texto.bodyMedium?.copyWith(color: CoresTocaEssa.textoSecundario),
        ),
        const SizedBox(height: EspacoTocaEssa.base),
        Wrap(
          spacing: EspacoTocaEssa.pequeno,
          children: [
            for (final (tipo, rotulo, icone) in const [
              (TipoPedido.musica, 'Música', Icons.music_note_rounded),
              (TipoPedido.alo, 'Alô', Icons.campaign_rounded),
            ])
              ChoiceChip(
                selected: _tipoPedido == tipo,
                showCheckmark: false,
                side: BorderSide(
                  color: _tipoPedido == tipo
                      ? CoresTocaEssa.bordaForte
                      : CoresTocaEssa.bordaVidro,
                ),
                avatar: Icon(icone, size: 18),
                label: Text(rotulo),
                onSelected: (_) => _mudarEstado(() {
                  _tipoPedido = tipo;
                  _mostrarDetalhesPedido = false;
                }),
              ),
          ],
        ),
        const SizedBox(height: EspacoTocaEssa.grande - 4),
        // Quem pede vem antes: o envio, dentro do campo, é o último passo.
        _construirIdentificacao(apresentacao),
        const SizedBox(height: EspacoTocaEssa.base + 4),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: Column(
            key: ValueKey(_tipoPedido),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: ehAlo
                ? _construirCamposAlo()
                : _construirCamposMusica(ehResenha),
          ),
        ),
      ],
    );
  }

  /// O único botão de lavanda da tela: redondo, dentro do campo do pedido.
  Widget _botaoEnviar(String dica) => Padding(
        padding: const EdgeInsets.only(right: 6),
        child: IconButton.filled(
          tooltip: _enviando ? 'Enviando...' : dica,
          onPressed: _enviando ? null : _pedirMusica,
          style: IconButton.styleFrom(
            fixedSize: const Size.square(48),
            backgroundColor: CoresTocaEssa.roxoClaro,
            foregroundColor: CoresTocaEssa.sobreLavanda,
          ),
          icon: _enviando
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: CoresTocaEssa.sobreLavanda))
              : const Icon(Icons.arrow_upward_rounded),
        ),
      );

  Widget _alternarDetalhes(String mostrar, String ocultar) => Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => _mudarEstado(
            () => _mostrarDetalhesPedido = !_mostrarDetalhesPedido,
          ),
          icon: Icon(
            _mostrarDetalhesPedido
                ? Icons.expand_less_rounded
                : Icons.add_rounded,
            size: 18,
          ),
          label: Text(_mostrarDetalhesPedido ? ocultar : mostrar),
        ),
      );

  List<Widget> _construirCamposMusica(bool ehResenha) => [
        CampoTexto(
          rotulo: 'Música',
          controlador: _musica,
          dica: 'Nome da música',
          capitalizacao: TextCapitalization.sentences,
          acaoTeclado: TextInputAction.next,
          pilula: true,
          sufixo: _botaoEnviar('Enviar pedido'),
        ),
        FutureBuilder<List<SugestaoDePedido>>(
          future: _sugestoes,
          builder: (context, acervo) => SugestoesDoAcervo(
            musica: _musica,
            artista: _artista,
            acervo: acervo.data ?? const [],
          ),
        ),
        const SizedBox(height: EspacoTocaEssa.base),
        CampoTexto(
          rotulo: 'Cantor ou banda',
          controlador: _artista,
          dica: 'Opcional',
          capitalizacao: TextCapitalization.words,
        ),
        // O que a galera já pediu: um toque e o pedido soma ao deles.
        FutureBuilder<List<PedidoMusical>>(
          future: _fila,
          builder: (context, fila) => ChipsMaisPedidas(
            espacoAcima: EspacoTocaEssa.base,
            fila: fila.data ?? const [],
            escolher: (item) => _mudarEstado(() {
              _musica.text = item.musica;
              _artista.text = item.artista ?? '';
            }),
          ),
        ),
        if (ehResenha) ...[
          const SizedBox(height: EspacoTocaEssa.medio),
          _InterruptorEuCanto(
            ativo: _formaParticipacao == FormaParticipacaoPedido.euCanto,
            alterar: (ativo) => _mudarEstado(() {
              _formaParticipacao = ativo
                  ? FormaParticipacaoPedido.euCanto
                  : FormaParticipacaoPedido.pedidoNormal;
            }),
          ),
          _alternarDetalhes('Adicionar detalhes', 'Ocultar detalhes'),
          if (_mostrarDetalhesPedido) ...[
            if (_formaParticipacao == FormaParticipacaoPedido.euCanto) ...[
              CampoTexto(
                rotulo: 'Tom preferido',
                controlador: _tomPreferido,
                dica: 'Opcional. Ex.: G, Am ou tom original',
                comprimentoMaximo: 30,
              ),
              const SizedBox(height: EspacoTocaEssa.base),
            ],
            CampoTexto(
              rotulo: 'Recado ou dedicação',
              controlador: _recado,
              dica: 'Opcional',
              capitalizacao: TextCapitalization.sentences,
              comprimentoMaximo: 240,
              linhas: 3,
            ),
          ],
        ],
      ];

  List<Widget> _construirCamposAlo() => [
        CampoTexto(
          rotulo: 'Para quem é o alô?',
          controlador: _destinatarioAlo,
          dica: 'Ex.: João, mesa 8 ou aniversariante',
          capitalizacao: TextCapitalization.words,
          pilula: true,
          sufixo: _botaoEnviar('Enviar alô'),
        ),
        const SizedBox(height: EspacoTocaEssa.pequeno),
        _alternarDetalhes('Adicionar mensagem', 'Ocultar mensagem'),
        if (_mostrarDetalhesPedido)
          CampoTexto(
            rotulo: 'Mensagem ou ocasião',
            controlador: _recado,
            dica: 'Opcional. Ex.: aniversário da Maria',
            capitalizacao: TextCapitalization.sentences,
            comprimentoMaximo: 240,
            linhas: 3,
          ),
      ];

  Widget _construirIdentificacao(Apresentacao apresentacao) {
    if (apresentacao.tipo == TipoApresentacao.publica &&
        _perfilPublico == null) {
      if (_nomeLembrado) {
        return _LinhaPedindoComo(
          nome: _nome.text,
          trocar: () => _mudarEstado(() => _nomeLembrado = false),
        );
      }
      return CampoTexto(
        rotulo: 'Seu nome',
        controlador: _nome,
        capitalizacao: TextCapitalization.words,
        ajuda: 'Seu nome e seus pedidos ficam salvos só neste aparelho.',
      );
    }

    return Row(
      children: [
        const Icon(
          Icons.account_circle_rounded,
          size: 20,
          color: CoresTocaEssa.roxoClaro,
        ),
        const SizedBox(width: EspacoTocaEssa.pequeno),
        Expanded(
          child: Text(
            'Enviando como ${_perfilPublico!.nome}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}

class _InterruptorEuCanto extends StatelessWidget {
  const _InterruptorEuCanto({required this.ativo, required this.alterar});

  final bool ativo;
  final ValueChanged<bool> alterar;

  @override
  Widget build(BuildContext context) => SwitchListTile.adaptive(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: EspacoTocaEssa.mini),
        title: const Text('Eu canto'),
        subtitle: Text(
          'O artista verá que você quer assumir o vocal.',
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: CoresTocaEssa.textoSecundario),
        ),
        value: ativo,
        onChanged: alterar,
      );
}

/// Antes do show (aberto pelo QR fixo, por exemplo), o pedido fica para o
/// dia: o artista vê ao montar a setlist.
String _subtituloDoPedido(Apresentacao apresentacao) =>
    apresentacao.status == StatusApresentacao.agendada
        ? 'O show é em ${formatarData(apresentacao.data).substring(0, 5)} · '
            'peça já a sua'
        : 'Seu pedido chega na hora para o artista.';

/// "Pedindo como Ana · Trocar": o nome lembrado, numa linha de vidro.
class _LinhaPedindoComo extends StatelessWidget {
  const _LinhaPedindoComo({required this.nome, required this.trocar});

  final String nome;
  final VoidCallback trocar;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(EspacoTocaEssa.base,
            EspacoTocaEssa.mini, EspacoTocaEssa.mini, EspacoTocaEssa.mini),
        decoration: BoxDecoration(
          color: const Color(0x0AFFFFFF),
          borderRadius: BorderRadius.circular(RaioTocaEssa.pilula),
          border: Border.all(color: CoresTocaEssa.bordaVidro),
        ),
        child: Row(
          children: [
            const Icon(Icons.account_circle_rounded,
                size: 20, color: CoresTocaEssa.roxoClaro),
            const SizedBox(width: EspacoTocaEssa.pequeno),
            Expanded(
              child: Text(
                'Pedindo como $nome',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            TextButton(onPressed: trocar, child: const Text('Trocar')),
          ],
        ),
      );
}
