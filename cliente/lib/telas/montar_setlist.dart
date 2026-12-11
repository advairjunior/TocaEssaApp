import 'package:flutter/material.dart';

import '../dominio/completar_setlist.dart';
import '../dominio/modelos.dart';
import '../infraestrutura/api_toca_essa.dart';
import '../tema/tema_toca_essa.dart';
import 'componentes.dart';
import 'componentes_lista.dart';
import 'componentes_movimento.dart';

part 'montar_setlist_acervo.dart';
part 'montar_setlist_anteriores.dart';
part 'montar_setlist_completar.dart';
part 'montar_setlist_esquecidas.dart';
part 'montar_setlist_pedidas.dart';

/// Monta a setlist do show escolhendo músicas do acervo: navega pelos
/// repertórios, marca músicas (ou todas de um repertório), busca em tudo e
/// adiciona no fim da setlist. Também recebe música avulsa.
/// Fecha devolvendo `true` quando a setlist mudou.
class MontarSetlist extends StatefulWidget {
  const MontarSetlist({
    super.key,
    required this.api,
    required this.apresentacaoId,
    required this.naSetlist,
    this.vocabulario = Vocabulario.musical,
  });

  final ApiTocaEssa api;
  final String apresentacaoId;
  final List<ItemDoSetlist> naSetlist;
  final Vocabulario vocabulario;

  @override
  State<MontarSetlist> createState() => _MontarSetlistState();
}

class _MontarSetlistState extends State<MontarSetlist> {
  Vocabulario get _v => widget.vocabulario;
  final _busca = TextEditingController();
  List<Repertorio>? _repertorios;
  String? _repertorioId;
  RelogioDoShow? _relogio;
  late List<ItemDoSetlist> _naSetlist = [...widget.naSetlist];
  // Em ordem de escolha, que é a ordem em que entram na setlist.
  final _selecionadas = <MusicaDoRepertorio>[];
  List<PedidoMusical> _pedidas = const [];
  List<MusicaEsquecida> _esquecidas = const [];
  List<Apresentacao> _anteriores = const [];
  String? _anteriorId;
  final _setlistsAnteriores = <String, List<ItemDoSetlist>>{};
  bool _salvando = false;
  bool _mudou = false;

  void _atualizar(VoidCallback mudanca) => setState(mudanca);

  @override
  void initState() {
    super.initState();
    _busca.addListener(() => setState(() {}));
    _carregar();
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    try {
      final repertorios = await widget.api.listarRepertorios();
      if (!mounted) return;
      setState(() {
        _repertorios = repertorios;
        _repertorioId = repertorios.firstOrNull?.id;
      });
    } catch (erro) {
      if (!mounted) return;
      setState(() => _repertorios = const []);
      mostrarErro(context, erro);
    }
    await _carregarPedidas();
    await _carregarEsquecidas();
    await _carregarAnteriores();
    try {
      final relogio = await widget.api.obterRelogio(widget.apresentacaoId);
      if (mounted) setState(() => _relogio = relogio);
    } catch (_) {
      // Sem relógio, o rodapé mostra só a quantidade.
    }
  }

  bool _estaNaSetlist(MusicaDoRepertorio musica) => _naSetlist.any((item) =>
      mesmaMusica(item.titulo, item.artista, musica.titulo, musica.artista));

  bool _selecionada(MusicaDoRepertorio musica) =>
      _selecionadas.any((escolhida) => escolhida.id == musica.id);

  // Pelo id: o acervo é recarregado depois de salvar uma avulsa.
  void _alternar(MusicaDoRepertorio musica) => setState(() {
        if (_selecionada(musica)) {
          _selecionadas.removeWhere((escolhida) => escolhida.id == musica.id);
        } else {
          _selecionadas.add(musica);
        }
      });

  /// Músicas na tela: da busca em todo o acervo ou do repertório escolhido.
  List<(MusicaDoRepertorio, String?)> _visiveis() {
    final repertorios = _repertorios ?? const <Repertorio>[];
    final termo = normalizarMusica(_busca.text);
    if (termo.isNotEmpty) {
      return [
        for (final repertorio in repertorios)
          for (final musica in repertorio.musicas)
            if (combinaComBusca(termo, [musica.titulo, musica.artista]))
              (musica, repertorio.nome),
      ];
    }
    if (_vendoPedidas) return _pedidasNoAcervo();
    if (_vendoEsquecidas) return _esquecidasNoAcervo();
    if (_vendoAnteriores) return _anterioresNoAcervo();
    final atual = repertorios.where((r) => r.id == _repertorioId).firstOrNull;
    return [for (final musica in atual?.musicas ?? const []) (musica, null)];
  }

  void _selecionarTodas(List<MusicaDoRepertorio> musicas) => setState(() {
        final livres =
            musicas.where((musica) => !_estaNaSetlist(musica)).toList();
        if (livres.every(_selecionada)) {
          final ids = {for (final musica in livres) musica.id};
          _selecionadas.removeWhere((escolhida) => ids.contains(escolhida.id));
        } else {
          _selecionadas.addAll(livres.where((musica) => !_selecionada(musica)));
        }
      });

  Future<void> _adicionar() async {
    setState(() => _salvando = true);
    try {
      await widget.api.adicionarMusicasAoSetlist(
          widget.apresentacaoId, [for (final m in _selecionadas) m.id]);
      if (mounted) Navigator.pop(context, true);
    } catch (erro) {
      if (mounted) mostrarErro(context, erro);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  Future<void> _adicionarAvulsa() async {
    final avulsa = await showDialog<_MusicaAvulsa>(
      context: context,
      builder: (_) => _DialogoMusicaAvulsa(
          vocabulario: _v, repertorios: _repertorios ?? const <Repertorio>[]),
    );
    if (avulsa == null || !mounted) return;
    try {
      final setlist = await widget.api.adicionarMusicaAvulsa(
        widget.apresentacaoId,
        titulo: avulsa.titulo,
        artista: avulsa.artista,
        tom: avulsa.tom,
        repertorioId: avulsa.repertorioId,
      );
      if (!mounted) return;
      setState(() {
        _naSetlist = setlist;
        _mudou = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${avulsa.titulo} entrou na ${_v.setlist}.')));
      // Salva no acervo: a música nova aparece no repertório escolhido.
      if (avulsa.repertorioId != null) await _carregarRepertorios();
    } catch (erro) {
      if (mounted) mostrarErro(context, erro);
    }
  }

  Future<void> _carregarRepertorios() async {
    try {
      final repertorios = await widget.api.listarRepertorios();
      if (mounted) setState(() => _repertorios = repertorios);
    } catch (_) {
      // A lista antiga continua valendo.
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (saiu, _) {
          if (!saiu) Navigator.pop(context, _mudou);
        },
        child: Scaffold(
          appBar: AppBar(title: Text('Montar ${_v.setlist}')),
          body: _repertorios == null
              ? const EsqueletoDeLista()
              : _construirCorpo(context),
          bottomNavigationBar: _construirRodape(context),
        ),
      );

  Widget _construirCorpo(BuildContext context) {
    final repertorios = _repertorios!;
    final visiveis = repertorios.isEmpty
        ? const <(MusicaDoRepertorio, String?)>[]
        : _visiveis();
    final buscando = _busca.text.trim().isNotEmpty;
    // O acervo pode ter centenas de músicas: as linhas só são montadas
    // quando aparecem na tela.
    return ConteudoMobileEmLista(
      cabecalho: [
        CampoDeBusca(controlador: _busca, dica: 'Buscar no acervo'),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _adicionarAvulsa,
            icon: const Icon(Icons.add_rounded),
            label: Text(_v.avulsa),
          ),
        ),
        if (repertorios.isEmpty)
          const EstadoVazio(
            icone: Icons.library_music_outlined,
            titulo: 'Nenhum repertório no acervo',
            descricao: 'Crie repertórios em Repertórios, no menu da sua '
                'conta, ou adicione músicas avulsas.',
          )
        else if (!buscando) ...[
          _chipsDoAcervo(repertorios),
          if (_vendoAnteriores) _seletorDoAnterior(),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () =>
                  _selecionarTodas([for (final (m, _) in visiveis) m]),
              child: Text(visiveis
                          .map((v) => v.$1)
                          .where((m) => !_estaNaSetlist(m))
                          .every(_selecionada) &&
                      visiveis.isNotEmpty
                  ? 'Desmarcar todas'
                  : 'Selecionar todas'),
            ),
          ),
        ],
      ],
      quantidade: visiveis.length,
      construir: (context, indice) {
        final (musica, repertorio) = visiveis[indice];
        return _LinhaDoAcervo(
          musica: musica,
          repertorio: repertorio,
          naSetlist: _estaNaSetlist(musica),
          setlist: _v.setlist,
          selecionada: _selecionada(musica),
          alternar: () => _alternar(musica),
        );
      },
      rodape: [
        if (repertorios.isNotEmpty && _vendoPedidas && !buscando)
          ..._linhasDasPedidasFora(),
        if (repertorios.isNotEmpty && _vendoAnteriores && !buscando)
          ..._linhasDosAnterioresFora(),
        if (repertorios.isNotEmpty &&
            visiveis.isEmpty &&
            !(_vendoPedidas && !buscando) &&
            !(_vendoAnteriores && !buscando && _itensDoAnterior.isNotEmpty))
          Padding(
            padding: const EdgeInsets.all(EspacoTocaEssa.grande),
            child: Text(
              buscando
                  ? 'Nenhuma música encontrada no acervo.'
                  : _vendoAnteriores
                      ? _v.setlistVazia
                      : 'Este repertório ainda não tem músicas.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: CoresTocaEssa.textoSecundario),
            ),
          ),
      ],
    );
  }

  Widget _construirRodape(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final total = _naSetlist.length + _selecionadas.length;
    // O tempo conta cada música do pout-pourri.
    final musicas = [
      for (final item in _naSetlist) item.titulo,
      for (final musica in _selecionadas) musica.titulo,
    ].fold(0, (soma, titulo) => soma + musicasNoTitulo(titulo));
    final estimada = _relogio?.duracaoEstimada(musicas) ??
        RelogioDoShow.ritmoPadrao * musicas;
    final contrato =
        _relogio == null ? null : compararComContrato(_relogio!, estimada);
    final resumo = '${_selecionadas.isEmpty ? '' : '+${_selecionadas.length} '
            '${_selecionadas.length == 1 ? 'selecionada' : 'selecionadas'} · '}'
        '$total ${total == 1 ? _v.musica : _v.musicas} ≈ '
        '${formatarTempoDoShow(estimada)}';
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          EspacoTocaEssa.base,
          EspacoTocaEssa.medio,
          EspacoTocaEssa.base,
          EspacoTocaEssa.medio,
        ),
        decoration: const BoxDecoration(
          color: CoresTocaEssa.superficie,
          border: Border(top: BorderSide(color: CoresTocaEssa.borda)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(resumo, style: texto.titleSmall),
            if (contrato != null)
              Text(contrato,
                  style: texto.bodySmall
                      ?.copyWith(color: CoresTocaEssa.textoSecundario)),
            if (_botaoDeCompletar(musicas) case final completar?) completar,
            const SizedBox(height: EspacoTocaEssa.pequeno),
            FilledButton.icon(
              onPressed: _selecionadas.isEmpty || _salvando ? null : _adicionar,
              icon: const Icon(Icons.playlist_add_rounded),
              label: Text('Adicionar à ${_v.setlist}'),
            ),
          ],
        ),
      ),
    );
  }
}
