part of 'painel_do_artista.dart';

extension _InicioDoPainelDoArtista on _PainelDoArtistaState {
  Widget _construirInicio(BuildContext context) => Scaffold(
        // O brilho do fundo sobe por trás do topo: sem faixa preta separada.
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          // A seta levava à tela de entrada do app e confundia quem já está
          // no painel; ela agora fica no menu da conta.
          automaticallyImplyLeading: false,
          toolbarHeight: 72,
          title: SaudacaoDoPainel(nome: _nomeDeSaudacao, agora: DateTime.now()),
          actions: [
            _MenuDaConta(
              enderecoFoto: _api.enderecoArquivo(_perfil?.fotoUrl),
              abrirPerfil: () => _selecionarAba(_AbaPainel.perfil),
              abrirRepertorios: _abrirRepertorios,
              abrirQrFixo: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => MeuQrFixo(api: _api))),
              abrirNovidades: () => abrirNovidades(context),
              irParaTelaInicial: () => Navigator.of(context)
                  .pushNamedAndRemoveUntil('/', (_) => false),
              sair: _sair,
            ),
            const SizedBox(width: EspacoTocaEssa.pequeno),
          ],
        ),
        floatingActionButton: _perfil == null
            ? null
            : FloatingActionButton.extended(
                onPressed: _salvando ? null : _novaApresentacao,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Nova apresentação'),
              ),
        body: FundoNoturno(
          child: ConteudoMobile(
            filho: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _conteudoDoInicio(context),
            ),
          ),
        ),
      );

  List<Widget> _conteudoDoInicio(BuildContext context) {
    if (_perfil == null) {
      return [
        const SizedBox(height: EspacoTocaEssa.grande),
        // Amigo que criou a conta só para tocar: o convite vem antes do perfil.
        ConvitesDoMusico(api: _api, artistaId: widget.conta.id),
        _ConviteCriarPerfil(
          criar: () => _selecionarAba(_AbaPainel.perfil),
        ),
      ];
    }
    return [
      const AvisoDeNovidades(),
      for (final apresentacao in _apresentacoesAoVivo) ...[
        _CartaoAoVivo(
          apresentacao: apresentacao,
          salvando: _salvando,
          abrir: () => _abrirApresentacao(apresentacao),
          abrirFila: () => _abrirApresentacao(apresentacao,
              aba: switch (apresentacao.tipo) {
                TipoApresentacao.louvor => _AbaPainel.setlist,
                TipoApresentacao.karaoke => _AbaPainel.karaoke,
                _ => _AbaPainel.fila,
              }),
          mostrarCodigo: () => _mostrarCodigo(apresentacao),
          encerrar: () => _alterarStatusApresentacao(
            apresentacao,
            StatusApresentacao.encerrada,
          ),
        ),
        const SizedBox(height: EspacoTocaEssa.grande),
      ],
      // Eventos de outros artistas em que esta conta toca.
      ConvitesDoMusico(api: _api, artistaId: widget.conta.id),
      if (_apresentacoes.isEmpty)
        const EstadoVazio(
          icone: Icons.mic_external_on_rounded,
          titulo: 'Nenhuma apresentação ainda',
          descricao:
              'Toque em Nova apresentação para preparar seu primeiro show.',
        )
      else ...[
        _AbasApresentacoes(
          selecionada: _filtroApresentacoes,
          apresentacoes: _apresentacoes,
          selecionar: (filtro) =>
              _mudarEstado(() => _filtroApresentacoes = filtro),
        ),
        const SizedBox(height: EspacoTocaEssa.base),
        if (_apresentacoesFiltradas.isEmpty)
          switch (_filtroApresentacoes) {
            _FiltroApresentacoes.proximas => const EstadoVazio(
                icone: Icons.event_outlined,
                titulo: 'Nenhum show agendado',
                descricao: 'Seus próximos shows aparecem aqui.',
              ),
            _FiltroApresentacoes.historico => const EstadoVazio(
                icone: Icons.history_rounded,
                titulo: 'Histórico vazio',
                descricao: 'Os shows encerrados ficam guardados aqui.',
              ),
          }
        else if (_filtroApresentacoes == _FiltroApresentacoes.proximas)
          _CarrosselDeIngressos(
            apresentacoes: _apresentacoesFiltradas,
            jaPassou: _jaPassou,
            abrir: _abrirApresentacao,
          )
        else
          _ListaApresentacoes(
            apresentacoes: _apresentacoesFiltradas,
            jaPassou: _jaPassou,
            abrir: _abrirApresentacao,
          ),
      ],
      const SizedBox(height: EspacoTocaEssa.grande),
      const TituloGrupo('Acervo'),
      _LinhaDoAcervo(
        repertorios: _repertorios,
        abrir: _abrirRepertorios,
        tocar: _tocarMusicas,
      ),
      // Espaço para o botão flutuante não cobrir o último item.
      const SizedBox(height: 88),
    ];
  }
}
