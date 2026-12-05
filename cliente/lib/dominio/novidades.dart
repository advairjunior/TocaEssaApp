import 'novidades_anteriores.dart';

/// O que mudou no app, para o artista ver em Novidades. A cada atualização
/// com algo que a pessoa nota, entra uma linha no topo, no mesmo envio.
/// Correção técnica que ninguém percebe fica de fora.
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

/// Da mais nova para a mais velha; as de antes de dezembro de 2026 ficam
/// em novidades_anteriores.dart.
final novidadesDoApp = <Novidade>[
  Novidade(
    data: DateTime(2026, 12, 5),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Convite do músico no visual novo',
    texto: 'Quem é convidado para tocar vê o convite num cartão com luz de '
        'palco, com o evento e quem convidou.',
  ),
  Novidade(
    data: DateTime(2026, 12, 5),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Retrospectiva com luz de palco',
    texto: 'O cartão do seu ano ganhou feixes de luz, o ano em letra '
        'elegante e os números na fonte de números, pronto para o story.',
  ),
  Novidade(
    data: DateTime(2026, 12, 5),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Números de Meus encontros',
    texto: 'O ano e a contagem de encontros, pedidos e tocadas aparecem na '
        'fonte de números, como no resto do app.',
  ),
  Novidade(
    data: DateTime(2026, 12, 5),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Meus encontros no visual novo',
    texto: 'A conta do público ganhou os títulos com a palavra de efeito e o '
        'criar perfil virou um botão logo abaixo do Entrar.',
  ),
  Novidade(
    data: DateTime(2026, 12, 5),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Novidades no visual novo',
    texto: 'Esta tela ganhou o fundo de palco e junta as novidades de cada '
        'dia num cartão.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'QR fixo no visual novo',
    texto: 'O seu QR fixo aparece num cartão com luz de palco, pronto para '
        'imprimir ou compartilhar.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.correcao,
    titulo: 'Linhas longas da cifra inteiras',
    texto: 'A linha comprida não perde mais a última letra no leitor nem '
        'quebra no editor: o acorde fica em cima da sílaba certa.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Escolher cifra no visual novo',
    texto: 'A tela de escolher a cifra mostra a capa da música e o link num '
        'cartão, com o fundo de palco.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Perfil artístico organizado em cartões',
    texto: 'Identidade, contatos e Pix ficaram cada um no seu cartão, e a TV '
        'conectada espera a música com a luz de palco.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Sem faixa preta no topo',
    texto: 'O acesso do artista, o perfil artístico e o perfil do participante '
        'deixam a luz de palco subir até o topo da tela.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'TV esperando no visual novo',
    texto: 'Antes de conectar, a TV mostra o código num cartão com luz de '
        'palco, mais fácil de ler da sala.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Escala do louvor no visual novo',
    texto: 'As opções de como escalar ficaram num cartão, a escolha marcada '
        'aparece melhor e as descrições das linhas ficaram mais discretas.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Karaokê do artista no visual novo',
    texto: 'Livre ou Roleta mostra melhor o que está marcado, e a playlist '
        'da noite virou um cartão, sem o título cortado.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Cifra mais fácil de ler',
    texto: 'A cifra ganhou uma fonte mais cheia: os acordes ficam em ouro e '
        'negrito, a letra num branco que cansa menos a vista e o nome da '
        'parte, como o Refrão, em cinza.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Louvor no fundo noturno',
    texto: 'Escolher quem você é no louvor ganhou o fundo de palco do app; '
        'a letra continua no fundo liso, para ler melhor.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Karaokê no fundo noturno',
    texto: 'A tela do karaokê para a galera ganhou o mesmo fundo de palco do '
        'resto do app, sem a faixa preta no topo.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Acesso do artista no visual novo',
    texto: 'A tela de entrar no painel ganhou o cartão de vidro, e criar '
        'conta virou um botão logo abaixo do Entrar.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Perfil do público no visual novo',
    texto: 'Entrar e criar o perfil do público ficou mais claro: o formulário '
        'num cartão de vidro e o criar perfil como botão, logo abaixo.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Seus pedidos com capa',
    texto: 'Na aba Pedir, cada pedido do público mostra a capa da música e '
        'a posição na fila, no mesmo jeito da fila do show.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Convite ao Pix no visual novo',
    texto: 'O "Gostou do show?" da aba Artista ganhou o mesmo vidro com '
        'luz do cartão de visita.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'O público vê o seu cartão de visita',
    texto: 'Na aba Artista, o público vê o mesmo cartão da prévia do seu '
        'perfil: foto, nome e apresentação, com luz de palco.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Seu perfil como cartão de visita',
    texto: 'No perfil artístico, a prévia de como o público vê virou um '
        'cartão com luz de palco, com a sua foto, o nome e a apresentação.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.correcao,
    titulo: 'Tipos de apresentação sem palavras cortadas',
    texto: 'Ao criar ou editar uma apresentação, os quatro tipos ficam em '
        'duas linhas, com o nome e a explicação inteiros no celular.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Tocar e ensaiar com o tom à vista',
    texto: 'Cada música tem a sua capa e o tom num selo à direita, para ler '
        'de relance antes de começar. As buscas do app viraram pílula.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Repertórios com capas',
    texto: 'Cada repertório mostra as capas das primeiras músicas, como '
        'discos numa estante, e as pedidas pelo público que ainda faltam '
        'no seu acervo ficam em destaque no topo.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Código do show em destaque',
    texto: 'Na aba Mais, o código que o público digita fica num cartão no '
        'topo, grande e fácil de ler; um toque mostra o QR e o link. Nas '
        'estatísticas, os números viram placar e a mais pedida ganha capa.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Setlist, fila e cifra no visual novo',
    texto: 'A setlist virou um placar: um traço por música, aceso a cada '
        'tocada, e a próxima numa cápsula com a capa. Na fila do público, '
        'a música tocando é um player de vidro e o seu pedido aparece em '
        'destaque. No leitor de cifras, só o Tocar fica em lavanda.',
  ),
  Novidade(
    data: DateTime(2026, 12, 4),
    tipo: TipoDeNovidade.novo,
    titulo: 'Visual novo: Palco Noturno',
    texto: 'O app ganhou cara nova, escura e com luz de palco. No show, a '
        'música tocando vira um player com o botão de finalizar no centro, '
        'os pendentes chegam um por vez numa pilha (deslize para aceitar '
        'ou recusar) e os pedidos abrem e pausam por um chip. No início, '
        'os próximos shows viram ingressos que deslizam para o lado. O '
        'público pede pelo botão dentro do campo, vê as mais pedidas da '
        'noite e não precisa digitar o nome de novo.',
  ),
  Novidade(
    data: DateTime(2026, 12, 3),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Show com mais cara de ao vivo',
    texto: 'A música tocando ganha barra de progresso e equalizador, para '
        'você e para o público, e o Ao vivo pulsa. Os pedidos pendentes '
        'ficam compactos (as recusas estão no ⋯), os números das '
        'estatísticas sobem ao abrir e, na aba Pedir, o público vê o que '
        'está tocando antes de pedir.',
  ),
  Novidade(
    data: DateTime(2026, 12, 3),
    tipo: TipoDeNovidade.novo,
    titulo: 'Resumo no fim do show',
    texto: 'Ao encerrar o show, o celular avisa como foi a noite: músicas '
        'tocadas, pedidos e a nota do público. Vale também para o show '
        'esquecido aberto que encerra sozinho.',
  ),
  Novidade(
    data: DateTime(2026, 12, 3),
    tipo: TipoDeNovidade.novo,
    titulo: 'Relógio do show avisa com a tela apagada',
    texto: 'Com "Avisar pedidos novos" ligado, o celular também avisa quando '
        'faltam 30 e 10 minutos do tempo contratado e quando ele acaba, '
        'mesmo no bolso.',
  ),
  Novidade(
    data: DateTime(2026, 12, 3),
    tipo: TipoDeNovidade.novo,
    titulo: 'Músicas esquecidas',
    texto: 'No Montar setlist, o chip "Esquecidas" junta as músicas do seu '
        'acervo que você não toca há mais de 3 meses, com quando foi a '
        'última vez. Bom para variar o show.',
  ),
  Novidade(
    data: DateTime(2026, 12, 3),
    tipo: TipoDeNovidade.novo,
    titulo: 'Aviso de salto de tom',
    texto: 'Ao editar a setlist, a música cujo tom fica longe do da anterior '
        '(como G e depois C#) mostra "Salto de tom". Arraste para uma ordem '
        'mais suave, se quiser.',
  ),
  Novidade(
    data: DateTime(2026, 12, 3),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Show esquecido aberto encerra sozinho',
    texto: 'Se o show ficar aberto 3 horas depois das horas contratadas (ou '
        'de 4 horas, sem contrato) sem nenhum pedido, ele encerra sozinho. '
        'O fim fica na hora do contrato, para não estragar o seu ritmo médio.',
  ),
  Novidade(
    data: DateTime(2026, 12, 3),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Rolagem no ritmo da música',
    texto: 'Na música em que você ainda não escolheu velocidade, a rolagem '
        'automática mostra "auto" e passa a cifra inteira no tempo que as '
        'suas músicas costumam durar. Mexeu na velocidade, vale a sua.',
  ),
  Novidade(
    data: DateTime(2026, 12, 3),
    tipo: TipoDeNovidade.novo,
    titulo: 'Aviso de pedido novo no celular',
    texto: 'Em Perfil, ligue "Avisar pedidos novos": o celular avisa cada '
        'pedido mesmo com o app fechado. No iPhone, o app precisa estar '
        'instalado na Tela de Início. E quem pede pode tocar em "Me avisar '
        'quando tocar".',
  ),
  Novidade(
    data: DateTime(2026, 12, 3),
    tipo: TipoDeNovidade.novo,
    titulo: 'Completar a setlist até as horas contratadas',
    texto: 'No Montar setlist de um show com horas contratadas, "Completar '
        'até 3h" marca as músicas que faltam: primeiro as pedidas para este '
        'show, depois os seus repertórios na ordem, no seu ritmo médio. '
        'Confira e toque em Adicionar.',
  ),
  Novidade(
    data: DateTime(2026, 12, 3),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'O app abre mesmo sem internet',
    texto: 'Depois de abrir o TocaEssa uma vez com internet, ele abre de novo '
        'mesmo se a rede cair no show, inclusive ao recarregar a página, com '
        'as suas setlists e cifras guardadas.',
  ),
  ...novidadesAnteriores,
];
