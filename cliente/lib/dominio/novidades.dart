import 'novidades_anteriores.dart';

/// O que mudou no app, para o artista ver em Novidades. Só entra mudança
/// grande, de impacto: função nova ou visual novo. Ajuste de tela, correção
/// e acabamento ficam de fora, mesmo que a pessoa note.
enum TipoDeNovidade {
  novo('Novo'),
  melhoria('Melhoria'),
  correcao('Correção');

  const TipoDeNovidade(this.rotulo);

  final String rotulo;
}

class Novidade {
  const Novidade({
    required this.data,
    required this.tipo,
    required this.titulo,
    required this.texto,
  });

  final DateTime data;
  final TipoDeNovidade tipo;
  final String titulo;
  final String texto;
}

/// Da mais nova para a mais velha; as mais antigas ficam em
/// novidades_anteriores.dart.
final novidadesDoApp = <Novidade>[
  Novidade(
    data: DateTime(2026, 12, 16),
    tipo: TipoDeNovidade.novo,
    titulo: 'Cifra direto no pedido',
    texto: 'Na fila, Abrir cifra abre a cifra que você colou no leitor, com '
        'Tocar que já começa o pedido, mesmo fora da setlist. Pedido sem '
        'cifra ganha o selo Sem cifra: toque e cole ali mesmo. O pedido '
        'usa o nome da música do seu repertório, mesmo com o cantor escrito '
        'errado. Na setlist, o aviso "sem cifra" agora junta os pedidos que '
        'vão tocar, para deixar o show pronto de uma vez.',
  ),
  Novidade(
    data: DateTime(2026, 12, 16),
    tipo: TipoDeNovidade.novo,
    titulo: 'O público acha a música no seu repertório',
    texto: 'Enquanto o público digita o pedido, aparecem as músicas do seu '
        'repertório que combinam: um toque completa a música e o cantor, e '
        'o pedido chega com o nome que você cadastrou.',
  ),
  Novidade(
    data: DateTime(2026, 12, 11),
    tipo: TipoDeNovidade.novo,
    titulo: 'Setlist de um show que já passou',
    texto: 'Em Montar setlist, o chip Shows anteriores traz a setlist do '
        'último show, já toda marcada e na mesma ordem: desmarque o que não '
        'quer e adicione. Dá para escolher qualquer outro show que já '
        'passou. No louvor, puxa dos louvores anteriores.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.novo,
    titulo: 'Visual novo: Palco Noturno',
    texto: 'O app inteiro ganhou cara nova, escura e com luz de palco, em '
        'todas as telas: do show ao karaokê, louvor, TV, perfil e conta do '
        'público. No show, a música tocando vira um player com o botão de '
        'finalizar no centro, os pendentes chegam um por vez numa pilha '
        '(deslize para aceitar ou recusar) e os pedidos abrem e pausam por '
        'um chip. No início, os próximos shows viram ingressos que deslizam '
        'para o lado. A cifra ganhou uma letra mais fácil de ler, com os '
        'acordes em dourado. O público pede pelo botão dentro do campo, vê '
        'as mais pedidas da noite e não precisa digitar o nome de novo.',
  ),
  ...novidadesAnteriores,
];
