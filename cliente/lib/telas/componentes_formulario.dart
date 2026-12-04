import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema/tema_toca_essa.dart';

part 'componentes_formulario_codigo.dart';

/// Campo de texto com rótulo acima, sem ícone e sem borda aparente.
class CampoTexto extends StatelessWidget {
  const CampoTexto({
    super.key,
    required this.rotulo,
    required this.controlador,
    this.dica,
    this.ajuda,
    this.teclado,
    this.capitalizacao = TextCapitalization.none,
    this.acaoTeclado,
    this.aoEnviar,
    this.linhas = 1,
    this.comprimentoMaximo,
    this.oculto = false,
    this.focoAutomatico = false,
    this.sufixo,
    this.pilula = false,
  });

  final String rotulo;
  final TextEditingController controlador;
  final String? dica;
  final String? ajuda;
  final TextInputType? teclado;
  final TextCapitalization capitalizacao;
  final TextInputAction? acaoTeclado;
  final ValueChanged<String>? aoEnviar;
  final int linhas;
  final int? comprimentoMaximo;

  /// Esconde o texto digitado, como em senhas.
  final bool oculto;

  /// Abre o teclado neste campo assim que a tela aparece.
  final bool focoAutomatico;

  /// Ação ao fim do campo, como colar ou limpar.
  final Widget? sufixo;

  /// Campo arredondado nas pontas, para o pedido com o envio dentro.
  final bool pilula;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RotuloCampo(rotulo),
          TextField(
            controller: controlador,
            autofocus: focoAutomatico,
            keyboardType: teclado,
            textCapitalization: capitalizacao,
            textInputAction: acaoTeclado,
            onSubmitted: aoEnviar,
            minLines: 1,
            maxLines: oculto ? 1 : linhas,
            obscureText: oculto,
            autocorrect: !oculto,
            enableSuggestions: !oculto,
            maxLength: comprimentoMaximo,
            decoration:
                decoracaoCampoTocaEssa(dica: dica, ajuda: ajuda, pilula: pilula)
                    .copyWith(suffixIcon: sufixo),
          ),
        ],
      );
}

InputDecoration decoracaoCampoTocaEssa(
    {String? dica, String? ajuda, bool pilula = false}) {
  OutlineInputBorder borda(Color cor, [double largura = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(
            pilula ? RaioTocaEssa.pilula : RaioTocaEssa.campo),
        borderSide: BorderSide(color: cor, width: largura),
      );
  return InputDecoration(
    hintText: dica,
    helperText: ajuda,
    helperMaxLines: 3,
    helperStyle: const TextStyle(color: CoresTocaEssa.textoSecundario),
    counterText: '',
    filled: true,
    // Campo de vidro: quase da cor do fundo, com a borda fina translúcida.
    fillColor: const Color(0x0AFFFFFF),
    border: borda(CoresTocaEssa.bordaVidro),
    enabledBorder: borda(CoresTocaEssa.bordaVidro),
    focusedBorder: borda(CoresTocaEssa.roxoClaro, 1.2),
    contentPadding: pilula ? const EdgeInsets.fromLTRB(22, 20, 8, 20) : null,
    // A pílula guarda a altura do botão de enviar de 48, com folga.
    constraints: pilula ? const BoxConstraints(minHeight: 56) : null,
  );
}

class RotuloCampo extends StatelessWidget {
  const RotuloCampo(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(
          left: EspacoTocaEssa.mini,
          bottom: EspacoTocaEssa.pequeno,
        ),
        child: Text(
          texto,
          style: Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(color: CoresTocaEssa.textoSecundario),
        ),
      );
}

class OpcaoSeletor<T> {
  const OpcaoSeletor({
    required this.valor,
    required this.titulo,
    required this.descricao,
    required this.icone,
  });

  final T valor;
  final String titulo;
  final String descricao;
  final IconData icone;
}

/// Cartões lado a lado para escolher entre poucas opções.
class SeletorOpcoes<T> extends StatelessWidget {
  const SeletorOpcoes({
    super.key,
    required this.opcoes,
    required this.selecionado,
    required this.aoSelecionar,
  });

  final List<OpcaoSeletor<T>> opcoes;
  final T selecionado;
  final ValueChanged<T> aoSelecionar;

  /// Duas por linha: em quatro colunas, títulos como "Pública" quebravam
  /// no meio da palavra no celular.
  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (var inicio = 0; inicio < opcoes.length; inicio += 2) ...[
            if (inicio > 0) const SizedBox(height: EspacoTocaEssa.medio),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _celula(opcoes[inicio]),
                  const SizedBox(width: EspacoTocaEssa.medio),
                  if (inicio + 1 < opcoes.length)
                    _celula(opcoes[inicio + 1])
                  else
                    const Spacer(),
                ],
              ),
            ),
          ],
        ],
      );

  Widget _celula(OpcaoSeletor<T> opcao) => Expanded(
        child: _CartaoOpcao(
          opcao: opcao,
          selecionada: opcao.valor == selecionado,
          tocar: () => aoSelecionar(opcao.valor),
        ),
      );
}

class _CartaoOpcao<T> extends StatelessWidget {
  const _CartaoOpcao({
    required this.opcao,
    required this.selecionada,
    required this.tocar,
  });

  final OpcaoSeletor<T> opcao;
  final bool selecionada;
  final VoidCallback tocar;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selecionada,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: tocar,
          borderRadius: BorderRadius.circular(RaioTocaEssa.cartao),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(EspacoTocaEssa.base),
            decoration: BoxDecoration(
              color: selecionada
                  ? CoresTocaEssa.roxo.withValues(alpha: .16)
                  : CoresTocaEssa.superficieElevada,
              borderRadius: BorderRadius.circular(RaioTocaEssa.cartao),
              border: Border.all(
                color:
                    selecionada ? CoresTocaEssa.roxoClaro : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      opcao.icone,
                      color: selecionada
                          ? CoresTocaEssa.roxoClaro
                          : CoresTocaEssa.textoSecundario,
                    ),
                    const Spacer(),
                    AnimatedOpacity(
                      opacity: selecionada ? 1 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: const Icon(
                        Icons.check_circle_rounded,
                        size: 20,
                        color: CoresTocaEssa.roxoClaro,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: EspacoTocaEssa.medio),
                Text(opcao.titulo, style: texto.titleMedium),
                const SizedBox(height: EspacoTocaEssa.mini),
                Text(
                  opcao.descricao,
                  style: texto.bodySmall
                      ?.copyWith(color: CoresTocaEssa.textoSecundario),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Campo de data que abre o calendário ao toque.
class CampoData extends StatelessWidget {
  const CampoData({
    super.key,
    required this.rotulo,
    required this.data,
    required this.tocar,
  });

  final String rotulo;
  final DateTime data;
  final VoidCallback tocar;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RotuloCampo(rotulo),
          // Vidro, com a mesma borda fina dos campos de texto.
          Material(
            color: const Color(0x0AFFFFFF),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(RaioTocaEssa.campo),
              side: const BorderSide(color: CoresTocaEssa.bordaVidro),
            ),
            child: InkWell(
              onTap: tocar,
              borderRadius: BorderRadius.circular(RaioTocaEssa.campo),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: EspacoTocaEssa.base,
                  vertical: 17,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatarDataPorExtenso(data),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 18,
                      color: CoresTocaEssa.roxoClaro,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
}

const mesesAbreviados = [
  'JAN', 'FEV', 'MAR', 'ABR', 'MAI', 'JUN', //
  'JUL', 'AGO', 'SET', 'OUT', 'NOV', 'DEZ',
];

const _meses = [
  'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', //
  'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
];

const _diasDaSemana = [
  'segunda',
  'terça',
  'quarta',
  'quinta',
  'sexta',
  'sábado',
  'domingo',
];

/// Ex.: "05 de setembro", sem dia da semana nem ano.
String formatarDiaEMes(DateTime data) =>
    '${data.day.toString().padLeft(2, '0')} de ${_meses[data.month - 1]}';

/// Ex.: "sábado, 5 de setembro"; o ano aparece só quando não é o atual.
String formatarDataPorExtenso(DateTime data) {
  final ano = data.year == DateTime.now().year ? '' : ' de ${data.year}';
  return '${_diasDaSemana[data.weekday - 1]}, ${data.day} de '
      '${_meses[data.month - 1]}$ano';
}
