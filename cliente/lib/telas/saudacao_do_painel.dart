import 'package:flutter/material.dart';

import '../tema/tema_toca_essa.dart';
import 'componentes_formulario.dart';

const _diasCurtos = ['SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM'];

/// "Bom dia" das 5h ao meio-dia, "Boa tarde" até as 18h e "Boa noite" no
/// resto, que é quando a maioria dos shows acontece.
String saudacaoDoMomento(DateTime agora) => switch (agora.hour) {
      >= 5 && < 12 => 'Bom dia',
      >= 12 && < 18 => 'Boa tarde',
      _ => 'Boa noite',
    };

/// Ex.: "SEX · 4 DEZ".
String dataCurtaDoDia(DateTime data) =>
    '${_diasCurtos[data.weekday - 1]} · ${data.day} '
    '${mesesAbreviados[data.month - 1]}';

/// Topo do painel: a data do dia em mono e a saudação com o nome em serifa.
class SaudacaoDoPainel extends StatelessWidget {
  const SaudacaoDoPainel({super.key, required this.nome, required this.agora});

  final String nome;
  final DateTime agora;

  @override
  Widget build(BuildContext context) {
    final titulo = Theme.of(context).textTheme.headlineSmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          dataCurtaDoDia(agora),
          style: TipografiaTocaEssa.numeros.copyWith(
            fontSize: 11,
            letterSpacing: 1.4,
            color: CoresTocaEssa.textoSecundario,
          ),
        ),
        const SizedBox(height: 2),
        Text.rich(
          TextSpan(children: [
            TextSpan(text: '${saudacaoDoMomento(agora)}, '),
            TextSpan(
              text: nome,
              style: TipografiaTocaEssa.serifa.copyWith(
                  fontSize: (titulo?.fontSize ?? 24) + 4,
                  color: CoresTocaEssa.texto),
            ),
          ]),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: titulo,
        ),
      ],
    );
  }
}
