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
import 'estilo_da_cifra.dart';
import 'escolher_para_repertorio.dart';
import 'leitor_de_cifras.dart';
import 'lista_reordenavel.dart';
import 'tocar_musicas.dart';

part 'gerenciar_repertorios_detalhe.dart';
part 'gerenciar_repertorios_acoes.dart';
part 'gerenciar_repertorios_musicas.dart';
part 'gerenciar_repertorios_formularios.dart';
part 'gerenciar_repertorios_lista.dart';
part 'gerenciar_repertorios_cifras.dart';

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
  List<CifraSemMusica> _semMusica = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
    _carregarPedidas();
    _carregarSemMusica();
  }

  Future<void> _carregarSemMusica() async {
    try {
      final cifras = await widget.api.listarCifrasSemMusica();
      if (mounted) setState(() => _semMusica = cifras);
    } catch (_) {
      // Sem a lista, a tela segue só com os repertórios.
    }
  }

  Future<void> _ligarCifra(CifraSemMusica cifra) async {
    final musica = await _escolherMusicaDoAcervo(context, _repertorios);
    if (musica == null || !mounted) return;
    try {
      await widget.api.ligarCifraAMusica(cifra.id, musica.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cifra ligada a ${musica.titulo}.')));
      await _carregarSemMusica();
    } catch (erro) {
      if (mounted) mostrarErro(context, erro);
    }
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
          actions: [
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
                        if (_semMusica.isNotEmpty) ...[
                          _CartaoCifrasSemMusica(
                              cifras: _semMusica, ligar: _ligarCifra),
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

/// O formulário de colar o link da playlist, usado na noite de karaokê.
Future<String?> pedirLinkDaPlaylistDoYouTube(BuildContext context) =>
    _pedirLinkDaPlaylist(context);
