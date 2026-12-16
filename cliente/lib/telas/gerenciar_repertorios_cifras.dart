part of 'gerenciar_repertorios.dart';

/// Cifras coladas que nenhuma música usa mais (o nome mudou, o cantor foi
/// escrito diferente): cada uma com o começo, para reconhecer, e o atalho
/// para ligar a uma música do acervo.
class _CartaoCifrasSemMusica extends StatelessWidget {
  const _CartaoCifrasSemMusica({required this.cifras, required this.ligar});

  final List<CifraSemMusica> cifras;
  final void Function(CifraSemMusica cifra) ligar;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return CartaoVidro(
      preenchimento: const EdgeInsets.all(EspacoTocaEssa.grande - 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Cifras sem música', style: texto.titleMedium),
          Text('Coladas num nome que nenhuma música usa mais',
              style: texto.bodySmall
                  ?.copyWith(color: CoresTocaEssa.textoSecundario)),
          for (final cifra in cifras) ...[
            const SizedBox(height: EspacoTocaEssa.base),
            Text(cifra.musica, style: texto.titleSmall),
            if (cifra.artista != null)
              Text(cifra.artista!,
                  style: texto.bodySmall
                      ?.copyWith(color: CoresTocaEssa.textoSecundario)),
            const SizedBox(height: EspacoTocaEssa.mini),
            Text(cifra.inicio,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: estiloDaCifra(
                    tamanho: 12, cor: CoresTocaEssa.textoSecundario)),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => ligar(cifra),
                icon: const Icon(Icons.link_rounded),
                label: const Text('Ligar a uma música'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// As músicas de todos os repertórios, com busca pelo nome.
Future<MusicaDoRepertorio?> _escolherMusicaDoAcervo(
    BuildContext context, List<Repertorio> repertorios) {
  final musicas = [for (final rep in repertorios) ...rep.musicas];
  return showModalBottomSheet<MusicaDoRepertorio>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _EscolhaDaMusica(musicas: musicas),
  );
}

class _EscolhaDaMusica extends StatefulWidget {
  const _EscolhaDaMusica({required this.musicas});
  final List<MusicaDoRepertorio> musicas;

  @override
  State<_EscolhaDaMusica> createState() => _EscolhaDaMusicaState();
}

class _EscolhaDaMusicaState extends State<_EscolhaDaMusica> {
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final busca = normalizarMusica(_busca);
    final achadas = widget.musicas
        .where((musica) => normalizarMusica(musica.titulo).contains(busca))
        .toList();
    return SafeArea(
      child: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.7,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(EspacoTocaEssa.base),
                child: TextField(
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Qual música é essa cifra?',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: (valor) => setState(() => _busca = valor),
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    for (final musica in achadas)
                      ListTile(
                        title: Text(musica.titulo),
                        subtitle: musica.artista == null
                            ? null
                            : Text(musica.artista!),
                        onTap: () => Navigator.pop(context, musica),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
