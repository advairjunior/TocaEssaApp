part of 'area_do_publico.dart';

class _AreaDoPublicoState extends State<AreaDoPublico> {
  late Future<Apresentacao?> _consulta;
  late Future<List<PedidoMusical>> _fila;
  // Acervo do artista para sugerir ao digitar; sem ele, o campo segue livre.
  late final Future<List<SugestaoDePedido>> _sugestoes = widget.api
      .listarSugestoesDoPedido(widget.codigoInicial)
      .catchError((Object _) => <SugestaoDePedido>[]);
  late final AvisosDoNavegador _avisos = widget.avisos ?? avisosDoNavegador();
  final _musica = TextEditingController();
  final _artista = TextEditingController();
  final _nome = TextEditingController();
  final _tomPreferido = TextEditingController();
  final _recado = TextEditingController();
  final _destinatarioAlo = TextEditingController();
  final _nomeCadastro = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  List<PedidoMusical> _meusPedidos = [];
  List<ParticipanteDaResenha> _participantesDaResenha = [];
  bool _enviando = false;
  bool _atualizando = false;
  bool _carregandoSessao = true;
  bool _autenticando = false;
  bool _enviandoFotoPublico = false;
  bool _gerandoRetrospectiva = false;
  bool _criandoConta = false;
  bool _mostrarTodosPedidos = false;
  bool _mostrarDetalhesPedido = false;

  /// Nome guardado no aparelho: aparece numa linha, sem pedir de novo.
  bool _nomeLembrado = false;
  FormaParticipacaoPedido _formaParticipacao =
      FormaParticipacaoPedido.pedidoNormal;
  TipoPedido _tipoPedido = TipoPedido.musica;
  int _abaSelecionada = 0;
  int _abaAntesDoPerfil = 0;
  bool _perfilDaResenha = false;
  String? _pedidoSendoCancelado;
  String? _pedidoSendoAvaliado;
  String? _tokenPublico;
  String _identificadorAvaliador =
      '${DateTime.now().microsecondsSinceEpoch}-${DateTime.now().millisecondsSinceEpoch}';
  Uint8List? _fotoRetrospectivaPublico;
  final _chaveRetrospectivaPublico = GlobalKey();
  PerfilPublico? _perfilPublico;
  EstatisticasDoPublico? _estatisticasPublico;
  TipoApresentacao? _tipoApresentacao;
  Timer? _atualizacaoAutomatica;
  AssinaturaTempoReal? _tempoReal;
  AtualizacaoEspalhada? _atualizacaoPorAviso;

  int get _indiceArtista =>
      _tipoApresentacao == TipoApresentacao.resenhaEntreAmigos ? 3 : 2;

  int get _indicePerfil => _indiceArtista + 1;

  String get _chavePedidos =>
      'pedidos_publico_${widget.codigoInicial.trim().toUpperCase()}';

  Iterable<PedidoMusical> get _pedidosExibidos =>
      _mostrarTodosPedidos ? _meusPedidos : _meusPedidos.take(2);

  ParticipanteDaResenha? get _minhaParticipacaoNaResenha {
    final id = _perfilPublico?.id;
    if (id == null) return null;
    for (final participante in _participantesDaResenha) {
      if (participante.publicoId == id) return participante;
    }
    return null;
  }

  /// A fila do show, buscada depois da consulta. Sem servidor, ela falha junto
  /// com a consulta e a tela mostra o aviso da consulta: o erro da fila não
  /// fica solto.
  Future<List<PedidoMusical>> _filaDepoisDaConsulta() {
    final fila = _consulta.then<List<PedidoMusical>>((apresentacao) =>
        apresentacao == null
            ? <PedidoMusical>[]
            : widget.api.listarFilaPublica(widget.codigoInicial,
                identificadorAvaliador: _identificadorAvaliador));
    fila.then((_) {}, onError: (_) {});
    return fila;
  }

  @override
  void initState() {
    super.initState();
    if (widget.revisitar) _abaSelecionada = 1;
    _consulta = widget.api
        .obterApresentacaoPublica(widget.codigoInicial)
        .then((apresentacao) {
      _tipoApresentacao = apresentacao?.tipo;
      // No louvor o roteiro faz tudo, e no karaokê a noite: pedidos e fila
      // não existem.
      if (_semPedidos && mounted) {
        _atualizacaoAutomatica?.cancel();
        _tempoReal?.encerrar();
        setState(() {});
      }
      return apresentacao;
    });
    _fila = _filaDepoisDaConsulta();
    // Reserva do tempo real (que avisa na hora): confere a cada minuto.
    // Com o salão cheio, metade das requisições no servidor grátis.
    _atualizacaoAutomatica = Timer.periodic(
      const Duration(seconds: 60),
      (_) => _atualizarSilenciosamente(),
    );
    _atualizacaoPorAviso = AtualizacaoEspalhada(_atualizarSilenciosamente);
    _tempoReal = AssinaturaTempoReal(
      widget.api.enderecoTempoReal(widget.codigoInicial),
      _atualizacaoPorAviso!.solicitar,
    );
    _restaurarDadosDoPublico();
  }

  ApiTocaEssa get _api => widget.api;
  String get _codigoInicial => widget.codigoInicial;
  bool get _montado => mounted;
  BuildContext get _contexto => context;
  void _mudarEstado(VoidCallback acao) => setState(acao);

  @override
  void dispose() {
    _atualizacaoAutomatica?.cancel();
    _tempoReal?.encerrar();
    _atualizacaoPorAviso?.encerrar();
    _musica.dispose();
    _artista.dispose();
    _nome.dispose();
    _tomPreferido.dispose();
    _recado.dispose();
    _destinatarioAlo.dispose();
    _nomeCadastro.dispose();
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  bool get _semPedidos =>
      _tipoApresentacao == TipoApresentacao.louvor ||
      _tipoApresentacao == TipoApresentacao.karaoke;

  @override
  Widget build(BuildContext context) => switch (_tipoApresentacao) {
        TipoApresentacao.louvor => RoteiroDoLouvorTela(
            api: _api, codigo: _codigoInicial, hinoInicial: widget.hinoInicial),
        TipoApresentacao.karaoke =>
          NoiteDeKaraokeDaGalera(api: _api, codigo: _codigoInicial),
        _ => _construirArea(context),
      };
}
