import 'package:flutter/material.dart';

import '../dominio/modelos.dart';
import '../tema/tema_toca_essa.dart';

/// Uma música da fila pública e quantas vezes foi pedida.
class MaisPedida {
  const MaisPedida(this.musica, this.artista, this.vezes);

  final String musica;
  final String? artista;
  final int vezes;
}

const _quantasMostrar = 4;

/// As músicas mais pedidas que ainda vão tocar (aguardando ou aceitas):
/// pedir uma delas soma ao pedido de quem já pediu. A mesma música escrita
/// com maiúsculas ou espaços diferentes conta junto.
List<MaisPedida> maisPedidasDaNoite(List<PedidoMusical> fila) {
  final porMusica = <String, MaisPedida>{};
  for (final pedido in fila.where(_vaiTocar)) {
    final chave = pedido.musica.trim().toLowerCase();
    final anterior = porMusica[chave];
    porMusica[chave] = MaisPedida(
      anterior?.musica ?? pedido.musica.trim(),
      anterior?.artista ?? pedido.artista,
      (anterior?.vezes ?? 0) + pedido.quantidadePedidos,
    );
  }
  final lista = porMusica.values.toList()
    ..sort((a, b) => b.vezes.compareTo(a.vezes));
  return lista.take(_quantasMostrar).toList();
}

bool _vaiTocar(PedidoMusical pedido) =>
    pedido.tipo == TipoPedido.musica &&
    pedido.musica.trim().isNotEmpty &&
    (pedido.status == StatusPedidoMusical.aguardando ||
        pedido.status == StatusPedidoMusical.aceito);

/// "MAIS PEDIDAS HOJE" e os chips; tocar num chip escolhe a música.
class ChipsMaisPedidas extends StatelessWidget {
  const ChipsMaisPedidas(
      {super.key,
      required this.fila,
      required this.escolher,
      this.espacoAcima = 0});

  final List<PedidoMusical> fila;
  final ValueChanged<MaisPedida> escolher;

  /// Só aparece quando há chips: sem pedidos, não sobra buraco.
  final double espacoAcima;

  @override
  Widget build(BuildContext context) {
    final mais = maisPedidasDaNoite(fila);
    if (mais.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: espacoAcima),
        Text(
          'MAIS PEDIDAS HOJE',
          style: TipografiaTocaEssa.numeros.copyWith(
              fontSize: 11,
              letterSpacing: 1.4,
              color: CoresTocaEssa.textoSecundario),
        ),
        const SizedBox(height: EspacoTocaEssa.pequeno),
        Wrap(
          spacing: EspacoTocaEssa.pequeno,
          runSpacing: EspacoTocaEssa.pequeno,
          children: [
            for (final item in mais)
              ActionChip(
                shape: const StadiumBorder(),
                side: const BorderSide(color: CoresTocaEssa.bordaVidro),
                backgroundColor: const Color(0x0AFFFFFF),
                label: Text(item.vezes > 1
                    ? '${item.musica} ×${item.vezes}'
                    : item.musica),
                onPressed: () => escolher(item),
              ),
          ],
        ),
      ],
    );
  }
}
