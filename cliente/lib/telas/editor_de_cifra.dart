import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../dominio/ajustar_cifra.dart';
import '../dominio/transpor_cifra.dart';
import '../tema/tema_toca_essa.dart';
import 'como_marcar_hinos.dart';
import 'estilo_da_cifra.dart';

const _tamanhoDaLetra = 15.0;
const _alturaDaLinha = 1.35;
// Largura de uma letra da JetBrains Mono em relação ao tamanho da fonte.
const _larguraDaLetra = .6;
const _margem = EspacoTocaEssa.base;

/// Tela cheia para colar ou corrigir a cifra; responde o texto já ajustado
/// ou nulo se cancelar.
Future<String?> pedirCifraEmTexto(
  BuildContext context, {
  required String titulo,
  String? texto,
  String oQue = 'Cifra',
}) =>
    Navigator.of(context).push<String>(MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) =>
          _EditorDeCifra(titulo: titulo, texto: texto ?? '', oQue: oQue),
    ));

class _EditorDeCifra extends StatefulWidget {
  const _EditorDeCifra(
      {required this.titulo, required this.texto, required this.oQue});

  final String titulo;
  final String texto;
  // "Cifra" ou, no louvor, "Letra".
  final String oQue;

  @override
  State<_EditorDeCifra> createState() => _EditorDeCifraState();
}

class _EditorDeCifraState extends State<_EditorDeCifra> {
  late final _texto = TextEditingController(text: widget.texto)
    ..addListener(() => setState(() {}));
  var _conferindo = false;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Cancelar',
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text('${widget.oQue} de ${widget.titulo}',
              maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            // Só na letra do louvor: o que cada marcação faz.
            if (widget.oQue == 'Letra')
              IconButton(
                tooltip: 'Como marcar as partes',
                icon: const Icon(Icons.help_outline_rounded),
                onPressed: () => mostrarComoMarcarAsPartes(context),
              ),
            Padding(
              padding: const EdgeInsets.only(right: EspacoTocaEssa.pequeno),
              child: FilledButton(
                onPressed: () =>
                    Navigator.pop(context, ajustarCifraColada(_texto.text)),
                child: const Text('Salvar'),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    _margem, EspacoTocaEssa.pequeno, _margem, 0),
                child: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                        value: false,
                        icon: Icon(Icons.edit_outlined),
                        label: Text('Editar')),
                    ButtonSegment(
                        value: true,
                        icon: Icon(Icons.fact_check_outlined),
                        label: Text('Conferir')),
                  ],
                  selected: {_conferindo},
                  onSelectionChanged: (escolha) {
                    FocusScope.of(context).unfocus();
                    setState(() => _conferindo = escolha.single);
                  },
                ),
              ),
              Expanded(
                child: _conferindo
                    ? _Conferencia(texto: ajustarCifraColada(_texto.text))
                    : _CampoSemQuebra(controlador: _texto),
              ),
            ],
          ),
        ),
      );
}

double _larguraDoTexto(Iterable<String> linhas, double minima) {
  final maior = linhas.fold<int>(
      0, (maior, linha) => linha.length > maior ? linha.length : maior);
  final largura = maior * _tamanhoDaLetra * _larguraDaLetra + _margem * 3;
  return largura > minima ? largura : minima;
}

final _estiloDaCifra =
    estiloDaCifra(tamanho: _tamanhoDaLetra, altura: _alturaDaLinha);

/// Campo sem quebra de linha: a linha comprida rola para o lado, para o
/// acorde ficar sempre em cima da sílaba enquanto se edita.
///
/// O campo tem a altura do texto inteiro e a tela rola por fora dele. No
/// Safari do iPhone quem põe o cursor é o campo do navegador por baixo do
/// Flutter, e ele não acompanha a rolagem de dentro de um campo: o toque numa
/// linha de baixo caía numa linha lá de cima.
class _CampoSemQuebra extends StatelessWidget {
  const _CampoSemQuebra({required this.controlador});

  final TextEditingController controlador;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        // Tocar para parar a letra que desliza conta como tocar no campo:
        // enquanto rola, o Flutter ignora toques no conteúdo, e na web o toque
        // "fora" fecharia o teclado.
        builder: (context, limites) => TextFieldTapRegion(
          child: SingleChildScrollView(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: _larguraDoTexto(
                    controlador.text.split('\n'), limites.maxWidth),
                child: TextField(
                  controller: controlador,
                  autofocus: controlador.text.isEmpty,
                  // Ocupa a tela toda mesmo com pouco texto: tocar embaixo
                  // ainda abre o teclado.
                  minLines: math.max(
                      1,
                      (limites.maxHeight - _margem * 2) ~/
                          (_tamanhoDaLetra * _alturaDaLinha)),
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  autocorrect: false,
                  enableSuggestions: false,
                  style: _estiloDaCifra,
                  decoration: const InputDecoration(
                    hintText: 'Cole aqui a letra com os acordes',
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.all(_margem),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

/// A cifra como o app entendeu: acordes reconhecidos em ouro e aviso nas
/// linhas que parecem de acordes mas têm algo que o app não entendeu.
class _Conferencia extends StatelessWidget {
  const _Conferencia({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final linhas = texto.split('\n');
    final problemas =
        linhas.where((linha) => acordesNaoReconhecidos(linha).isNotEmpty);
    final textos = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
              _margem, EspacoTocaEssa.medio, _margem, 0),
          child: Text(
            switch (problemas.length) {
              0 => 'Acordes em ouro mudam de tom.',
              1 => '1 linha para conferir',
              final n => '$n linhas para conferir',
            },
            style: textos.bodyMedium?.copyWith(
                color: problemas.isEmpty
                    ? CoresTocaEssa.textoSecundario
                    : CoresTocaEssa.perigo),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, limites) => SingleChildScrollView(
              padding: const EdgeInsets.all(_margem),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: limites.maxWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final linha in linhas) ..._linha(linha, textos),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _linha(String linha, TextTheme textos) {
    if (linha.trim().isEmpty) {
      return const [SizedBox(height: _tamanhoDaLetra * .9)];
    }
    final estranhas = acordesNaoReconhecidos(linha);
    return [
      Text(linha,
          softWrap: false,
          // Como no leitor; a linha com dúvida fica em vermelho, longe do
          // ouro dos acordes.
          style: estranhas.isEmpty
              ? estiloDaLinhaDaCifra(linha, tamanho: _tamanhoDaLetra)
                  .copyWith(height: _alturaDaLinha)
              : _estiloDaCifra.copyWith(color: CoresTocaEssa.perigo)),
      if (estranhas.isNotEmpty)
        Text('Não entendi: ${estranhas.join(', ')}',
            style: textos.bodySmall?.copyWith(color: CoresTocaEssa.perigo)),
    ];
  }
}
