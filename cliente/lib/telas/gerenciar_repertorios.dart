import 'package:flutter/material.dart';

import '../dominio/modelos.dart';
import '../infraestrutura/abrir_url_externa.dart';
import '../infraestrutura/api_toca_essa.dart';
import '../tema/tema_toca_essa.dart';
import 'colar_cifras.dart';
import 'capa_gerada.dart';
import 'componentes.dart';
import 'componentes_formulario.dart';
import 'componentes_lista.dart';
import 'componentes_movimento.dart';
import 'componentes_vidro.dart';
import 'escolher_para_repertorio.dart';
import 'leitor_de_cifras.dart';
import 'lista_reordenavel.dart';
import 'tocar_musicas.dart';

part 'gerenciar_repertorios_detalhe.dart';
part 'gerenciar_repertorios_acoes.dart';
part 'gerenciar_repertorios_musicas.dart';
part 'gerenciar_repertorios_formularios.dart';
part 'gerenciar_repertorios_lista.dart';

class GerenciarRepertorios extends StatefulWidget {
  const GerenciarRepertorios({
    super.key,
    required this.api,
    this.abrirUrl = abrirNaAbaDaCifra,
  });
  final ApiTocaEssa api;
  final Future<void> Function(Uri url) abrirUrl;

  @override
  State<GerenciarRepertorios> createState() => _GerenciarRepertoriosState();
}

class _GerenciarRepertoriosState extends State<GerenciarRepertorios> {
  List<Repertorio> _repertorios = [];
  // Pedidas pelo público nos shows e ainda fora de todos os repertórios.
  List<PedidaForaDoRepertorio> _pedidas = [];
  bool _carregando = true;
  bool _lendoPlaylist = false;

  @override
  void initState() {
    super.initState();
    _carregar();
    _carregarPedidas();
  }

  Future<void> _carregarPedidas() async {
    try {
      final pedidas = await widget.api.listarPedidasForaDoRepertorio();
      if (mounted) setState(() => _pedidas = pedidas);
    } catch (_) {
      // Sem a lista, a tela segue só com os repertórios.
    }
  }

  Future<void> _levarPedidas() async {
    await escolherParaRepertorio(
      context,
      api: widget.api,
      titulo: 'Pedidas pelo público',
      opcoes: [
        for (final pedida in _pedidas)
          OpcaoParaRepertorio(
            musica: (
              titulo: pedida.musica,
              artista: pedida.artista,
              tom: null,
              linkDoVideo: null
            ),
            detalhe: pedida.resumo,
          ),
      ],
    );
    if (!mounted) return;
    await Future.wait([_carregar(), _carregarPedidas()]);
  }

  Future<void> _carregar() async {
    try {
      final lista = await widget.api.listarRepertorios();
      if (!mounted) return;
      setState(() => _repertorios = lista);
    } catch (erro) {
      if (mounted) mostrarErro(context, erro);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _criarRepertorio() async {
    final nome = await _pedirNome(context,
        titulo: 'Novo repertório', rotulo: 'Nome do repertório');
    if (nome == null || !mounted) return;
    try {
      final criado = await widget.api.criarRepertorio(nome);
      if (!mounted) return;
      _abrirDetalhe(criado); // a lista é recarregada ao voltar via _carregar()
    } catch (erro) {
      if (mounted) mostrarErro(context, erro);
    }
  }

  /// Lê a playlist de karaokê do YouTube e leva os vídeos, já com o título
  /// limpo, para um repertório: importar de novo só traz os novos.
  Future<void> _importarPlaylist() async {
    final link = await _pedirLinkDaPlaylist(context);
    if (link == null || !mounted) return;
    setState(() => _lendoPlaylist = true);
    try {
      final playlist = await widget.api.lerPlaylistDoYouTube(link);
      if (!mounted) return;
      setState(() => _lendoPlaylist = false);
      await escolherParaRepertorio(
        context,
        api: widget.api,
        titulo: 'Importar "${playlist.titulo}"',
        nomeSugerido: playlist.titulo,
        opcoes: [
          for (final video in playlist.musicas)
            OpcaoParaRepertorio(
              musica: (
                titulo: video.titulo,
                artista: null,
                tom: null,
                linkDoVideo: video.linkDoVideo
              ),
            ),
        ],
      );
      if (mounted) await _carregar();
    } catch (erro) {
      if (mounted) mostrarErro(context, erro);
    } finally {
      if (mounted) setState(() => _lendoPlaylist = false);
    }
  }

  void _abrirDetalhe(Repertorio rep) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => _DetalheRepertorio(
            api: widget.api, repertorio: rep, abrirUrl: widget.abrirUrl),
      ),
    ).then((_) {
      if (mounted) _carregar();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Meus repertórios'),
          bottom: _lendoPlaylist
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(2),
                  child: LinearProgressIndicator(minHeight: 2),
                )
              : null,
          actions: [
            IconButton(
              tooltip: 'Importar playlist do YouTube',
              icon: const Icon(Icons.smart_display_outlined),
              onPressed: _lendoPlaylist ? null : _importarPlaylist,
            ),
            IconButton(
              tooltip: 'Novo repertório',
              icon: const Icon(Icons.add_rounded),
              onPressed: _criarRepertorio,
            ),
          ],
        ),
        body: _carregando
            ? const EsqueletoDeLista()
            : _repertorios.isEmpty
                ? Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const EstadoVazio(
                            icone: Icons.queue_music_rounded,
                            titulo: 'Nenhum repertório ainda',
                            descricao:
                                'Crie um repertório com as músicas do seu show '
                                'e importe no setlist de cada apresentação.',
                          ),
                          FilledButton.icon(
                            onPressed: _criarRepertorio,
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Criar repertório'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ConteudoMobile(
                    filho: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_pedidas.isNotEmpty) ...[
                          _CartaoPedidas(pedidas: _pedidas, ver: _levarPedidas),
                          const SizedBox(height: EspacoTocaEssa.base),
                        ],
                        for (final rep in _repertorios)
                          Padding(
                            padding: const EdgeInsets.only(
                                bottom: EspacoTocaEssa.medio),
                            child: _LinhaRepertorio(
                              repertorio: rep,
                              abrir: () => _abrirDetalhe(rep),
                            ),
                          ),
                      ],
                    ),
                  ),
      );
}

/// O mesmo formulário de colar o link, para a noite de karaokê.
Future<String?> pedirLinkDaPlaylistDoYouTube(BuildContext context) =>
    _pedirLinkDaPlaylist(context);
