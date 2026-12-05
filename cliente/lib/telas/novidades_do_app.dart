import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../dominio/novidades.dart';
import '../tema/tema_toca_essa.dart';
import 'componentes.dart';
import 'componentes_vidro.dart';

const _chaveDasVistas = 'novidades_vistas_ate';

/// Data da novidade mais nova que este aparelho já viu; o aviso do painel
/// e o menu da conta olham o mesmo valor.
final _vistasAte = ValueNotifier<DateTime?>(null);
bool _vistasLidas = false;

Future<void> _lerVistas() async {
  if (_vistasLidas) return;
  try {
    final preferencias = await SharedPreferences.getInstance();
    _vistasAte.value =
        DateTime.tryParse(preferencias.getString(_chaveDasVistas) ?? '');
  } catch (_) {
    // Sem o guardado, tudo conta como novo.
  }
  _vistasLidas = true;
}

String _dia(DateTime data) =>
    '${data.year}-${data.month.toString().padLeft(2, '0')}-'
    '${data.day.toString().padLeft(2, '0')}';

/// Abre a lista e marca tudo como visto.
Future<void> abrirNovidades(BuildContext context,
    {List<Novidade>? novidades}) async {
  final lista = novidades ?? novidadesDoApp;
  await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => NovidadesDoApp(novidades: lista)));
  if (lista.isEmpty) return;
  _vistasAte.value = lista.first.data;
  try {
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setString(_chaveDasVistas, _dia(lista.first.data));
  } catch (_) {
    // Só não fica guardado: o aviso volta na próxima abertura.
  }
}

/// "Novidades no app · 2 novas" no topo do painel, até a pessoa abrir.
class AvisoDeNovidades extends StatefulWidget {
  const AvisoDeNovidades({super.key, this.novidades});

  final List<Novidade>? novidades;

  @override
  State<AvisoDeNovidades> createState() => _AvisoDeNovidadesState();
}

class _AvisoDeNovidadesState extends State<AvisoDeNovidades> {
  @override
  void initState() {
    super.initState();
    _vistasLidas = false;
    _lerVistas().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<DateTime?>(
        valueListenable: _vistasAte,
        builder: (context, vistasAte, _) {
          final lista = widget.novidades ?? novidadesDoApp;
          final novas = !_vistasLidas
              ? 0
              : lista
                  .where((n) => vistasAte == null || n.data.isAfter(vistasAte))
                  .length;
          if (novas == 0) return const SizedBox.shrink();
          // Pílula de uma linha: não disputa com o show ao vivo logo abaixo.
          return Padding(
            padding: const EdgeInsets.only(bottom: EspacoTocaEssa.base),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Material(
                color: const Color(0x0DFFFFFF),
                shape: const StadiumBorder(
                    side: BorderSide(color: CoresTocaEssa.bordaVidro)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(RaioTocaEssa.pilula),
                  onTap: () => abrirNovidades(context, novidades: lista),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: EspacoTocaEssa.base),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.auto_awesome_rounded,
                              size: 18, color: CoresTocaEssa.rosa),
                          const SizedBox(width: EspacoTocaEssa.pequeno),
                          Flexible(
                            child: Text(
                              'Novidades no app · $novas '
                              '${novas == 1 ? 'nova' : 'novas'}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          ),
                          const SizedBox(width: EspacoTocaEssa.mini),
                          const Icon(Icons.chevron_right_rounded, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
}

/// A lista de novidades, agrupada por dia.
class NovidadesDoApp extends StatelessWidget {
  const NovidadesDoApp({super.key, required this.novidades});

  final List<Novidade> novidades;

  @override
  Widget build(BuildContext context) {
    final dias = <DateTime, List<Novidade>>{};
    for (final novidade in novidades) {
      dias.putIfAbsent(novidade.data, () => []).add(novidade);
    }
    final textos = Theme.of(context).textTheme;
    return Scaffold(
      // O fundo de palco sobe por trás do topo: sem faixa preta.
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Novidades'),
      ),
      body: FundoNoturno(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
                EspacoTocaEssa.base,
                EspacoTocaEssa.pequeno,
                EspacoTocaEssa.base,
                EspacoTocaEssa.enorme),
            children: [
              Text.rich(
                TextSpan(children: [
                  const TextSpan(text: 'O que há de '),
                  TextSpan(
                      text: 'novo',
                      style: TipografiaTocaEssa.serifa.copyWith(
                          fontSize:
                              (textos.headlineSmall?.fontSize ?? 24) + 4)),
                ]),
                style: textos.headlineSmall,
              ),
              for (final MapEntry(key: dia, value: doDia) in dias.entries) ...[
                Padding(
                  padding: const EdgeInsets.only(
                      top: EspacoTocaEssa.grande,
                      bottom: EspacoTocaEssa.pequeno),
                  child: Text(formatarData(dia),
                      style: TipografiaTocaEssa.numeros.copyWith(
                          fontSize: 13,
                          letterSpacing: 1,
                          color: CoresTocaEssa.textoSecundario)),
                ),
                // As novidades do dia dividem um cartão, com linha fina entre
                // elas.
                CartaoVidro(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, novidade) in doDia.indexed) ...[
                        if (i > 0)
                          const Divider(
                              height: EspacoTocaEssa.grande,
                              color: CoresTocaEssa.bordaVidro),
                        _CartaoDaNovidade(novidade),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CartaoDaNovidade extends StatelessWidget {
  const _CartaoDaNovidade(this.novidade);

  final Novidade novidade;

  Color get _cor => switch (novidade.tipo) {
        TipoDeNovidade.novo => CoresTocaEssa.rosa,
        TipoDeNovidade.melhoria => CoresTocaEssa.roxoClaro,
        TipoDeNovidade.correcao => CoresTocaEssa.sucesso,
      };

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: EspacoTocaEssa.pequeno, vertical: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(RaioTocaEssa.pilula),
                border: Border.all(color: _cor.withValues(alpha: .6)),
              ),
              child: Text(novidade.tipo.rotulo,
                  style: TextStyle(color: _cor, fontSize: 12)),
            ),
            const SizedBox(width: EspacoTocaEssa.pequeno),
            Expanded(
              child: Text(novidade.titulo,
                  style: Theme.of(context).textTheme.titleMedium),
            ),
          ]),
          const SizedBox(height: EspacoTocaEssa.mini),
          Text(novidade.texto,
              style: const TextStyle(color: CoresTocaEssa.textoSecundario)),
        ],
      );
}
