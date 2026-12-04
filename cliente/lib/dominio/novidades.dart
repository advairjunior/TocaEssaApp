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

/// Da mais nova para a mais velha.
final novidadesDoApp = <Novidade>[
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
  Novidade(
    data: DateTime(2026, 11, 3),
    tipo: TipoDeNovidade.novo,
    titulo: 'QR fixo e pedidos antes do show',
    texto: 'Em Meu QR fixo, no menu da conta, está um QR que nunca muda: '
        'imprima uma vez para a plaquinha ou ponha na bio. Ele abre o show '
        'de hoje ou o próximo, e o público já pode pedir antes. No Montar '
        'setlist, as "Pedidas para este show" aparecem primeiro.',
  ),
  Novidade(
    data: DateTime(2026, 10, 29),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Aviso quando um músico entra',
    texto: 'Na resenha e no louvor, aparece "Bia entrou na Resenha House" '
        'assim que alguém aceita o seu convite, em qualquer aba do evento.',
  ),
  Novidade(
    data: DateTime(2026, 10, 29),
    tipo: TipoDeNovidade.novo,
    titulo: 'Passar o comando da TV',
    texto: 'Em Letra na TV, passe a linha da TV para outra pessoa pelo QR: '
        'ela acompanha a letra no celular dela, sem conta, e você retoma '
        'quando quiser.',
  ),
  Novidade(
    data: DateTime(2026, 10, 29),
    tipo: TipoDeNovidade.novo,
    titulo: 'Músicos da noite',
    texto: 'No Mais da resenha ou do louvor, convide os amigos músicos por '
        'link. Eles veem a setlist e as suas cifras daquela noite, e só '
        'dela. O público continua entrando pelo código.',
  ),
  Novidade(
    data: DateTime(2026, 10, 29),
    tipo: TipoDeNovidade.novo,
    titulo: 'Letra na TV',
    texto: 'Abra tocaessaapp.onrender.com/tv na TV, conecte pelo código no '
        'Mais da resenha e a letra aparece deitada e grande, seguindo a seta '
        'da sua cifra. Entre as músicas, a TV mostra o A seguir, o QR e as '
        'fotos dos stories.',
  ),
  Novidade(
    data: DateTime(2026, 10, 29),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Tamanho da letra pelo controle da TV',
    texto: 'As setas para cima e para baixo do controle aumentam e diminuem '
        'a letra; a TV guarda o tamanho.',
  ),
  Novidade(
    data: DateTime(2026, 10, 29),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Rolagem lembra a velocidade',
    texto: 'Cada música guarda a velocidade da rolagem automática que você '
        'escolheu.',
  ),
  Novidade(
    data: DateTime(2026, 10, 29),
    tipo: TipoDeNovidade.correcao,
    titulo: 'Link da resenha e do louvor',
    texto: 'Quem abre o link não cai mais na tela inicial ao tocar em '
        'voltar.',
  ),
  Novidade(
    data: DateTime(2026, 10, 27),
    tipo: TipoDeNovidade.novo,
    titulo: 'Nota da galera no karaokê',
    texto: 'A galera dá estrelas na hora, o placar da noite aparece e sai a '
        'Voz da noite, com cartão para compartilhar.',
  ),
  Novidade(
    data: DateTime(2026, 10, 26),
    tipo: TipoDeNovidade.novo,
    titulo: 'Noite de karaokê',
    texto: 'Cole a playlist do YouTube, sorteie a ordem de quem canta e cada '
        'um começa e termina a sua vez pelo próprio celular.',
  ),
  Novidade(
    data: DateTime(2026, 10, 26),
    tipo: TipoDeNovidade.novo,
    titulo: 'Tocar sem show',
    texto: 'Toque e ensaie as músicas do acervo sem criar um show.',
  ),
  Novidade(
    data: DateTime(2026, 10, 26),
    tipo: TipoDeNovidade.novo,
    titulo: 'Retrospectiva do louvor',
    texto: 'Ao encerrar o louvor, o cartão traz a selfie, quem cantou e '
        'tocou, o lugar e a data.',
  ),
  Novidade(
    data: DateTime(2026, 10, 23),
    tipo: TipoDeNovidade.novo,
    titulo: 'Coral no louvor',
    texto: 'Marque (Coral) na letra e quem não está no microfone canta '
        'junto, com a entrada e a parada.',
  ),
  Novidade(
    data: DateTime(2026, 10, 21),
    tipo: TipoDeNovidade.novo,
    titulo: 'Compartilhar a cifra',
    texto: 'No leitor, mande o link de uma cifra colada: abre direto nela, '
        'sem conta.',
  ),
  Novidade(
    data: DateTime(2026, 10, 21),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Busca e repertórios',
    texto: 'Busca na setlist e nos hinos, e as músicas pedidas pelo público '
        'vão para um repertório.',
  ),
  Novidade(
    data: DateTime(2026, 10, 20),
    tipo: TipoDeNovidade.novo,
    titulo: 'Escala automática do louvor',
    texto: 'O app reveza quem canta cada parte, com cada pessoa na sua cor.',
  ),
  Novidade(
    data: DateTime(2026, 10, 17),
    tipo: TipoDeNovidade.melhoria,
    titulo: 'Editor de cifra em tela cheia',
    texto: 'Colar e corrigir a cifra sem quebra de linha, com conferência '
        'antes de salvar.',
  ),
  Novidade(
    data: DateTime(2026, 10, 15),
    tipo: TipoDeNovidade.novo,
    titulo: 'Stories do show',
    texto: 'O público grava pedaços do show e você vê tudo na galeria, no '
        'jeito das redes sociais.',
  ),
  Novidade(
    data: DateTime(2026, 10, 13),
    tipo: TipoDeNovidade.novo,
    titulo: 'Sem internet no show',
    texto: 'A setlist e as cifras ficam guardadas no aparelho e as tocadas '
        'sobem quando a internet voltar.',
  ),
];
