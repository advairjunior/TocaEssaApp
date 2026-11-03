# QR permanente do artista e pedidos antes do show — desenho

> 2026-11-03 · veio da análise de concorrentes (TocaAí, NoSongRequests).
> Estado: aprovado em 2026-11-03 (inclusive as rotas públicas novas).

## Problema

Cada show tem o próprio código. A plaquinha impressa, o adesivo do violão e o
link da bio do Instagram só servem para uma noite. E o público só pede música
quando o show já está acontecendo, mas o artista monta a setlist antes.

## O que já existe (achado na leitura do código)

- O servidor **já aceita pedido com o show agendado**: `PedidosAbertos` nasce
  `true` e `CriarPedido` só recusa pedidos pausados ou show encerrado
  (`RepositorioTocaEssa.Pedidos.cs:28`). Falta só um caminho para o público
  chegar ao show antes da hora e o artista enxergar esses pedidos ao montar a
  setlist.
- Links com código já abrem telas por `#/<tipo>/<valor>` (`main.dart`,
  `_telaDoLink`); o servidor já redireciona `/tv` para `/#/tv`
  (`RotasDaTv.cs`).
- O QR do show está em `codigo_da_apresentacao_cartao.dart`.

## Decisões

1. **Código fixo do artista:** 6 caracteres do mesmo alfabeto do código do
   show (`CaracteresCodigo`, sem 0/O/1/I). Nasce na primeira vez que o artista
   abre "Meu QR fixo" e nunca muda (a plaquinha não pode estragar). Tabela
   nova `CodigosFixosDosArtistas` (`ArtistaId`, `Codigo` único, `CriadoEm`),
   `CREATE TABLE IF NOT EXISTS`, no mesmo padrão dos convites dos músicos;
   a tabela de perfis não é tocada e nenhum dado existente é alterado.
2. **Link curto:** `tocaessaapp.onrender.com/a/CODIGO`. O servidor redireciona
   para `/#/a/CODIGO` (igual ao `/tv`), e o QR fica pequeno e fácil de ler.
3. **Qual show o link abre** (só shows do tipo **Pública** — resenha, louvor e
   karaokê têm o próprio convite e nunca aparecem por aqui):
   1. show em andamento;
   2. senão, o show agendado mais próximo com data de hoje em diante;
   3. empate no mesmo dia: ordem do nome do show (a apresentação não guarda
      a hora em que foi criada).
   "Hoje" é a data de São Paulo.
   Agendado com data passada ("Já passou") não conta.
4. **Sem show:** a tela mostra foto e nome do artista, "Nenhum show agendado
   agora" e os botões de Instagram/WhatsApp que o artista já escolheu exibir.
5. **Pedidos antes do show:** quem abre um show agendado pelo link já pode
   pedir (o servidor já deixa). A tela do público diz "O show é em 15/11 ·
   peça já a sua". O artista vê os pedidos no **Montar setlist**, num chip
   "Pedidas para este show (7)" junto dos repertórios, com as mais pedidas
   primeiro. Marcar adiciona à setlist como qualquer música. Quem não quiser
   pedido antecipado desliga o "Receber pedidos" que já existe.
6. **Do lado do artista:** "Meu QR fixo" no grupo Perfil do menu da conta: o
   QR grande, o link, Copiar e Compartilhar. Reaproveita o cartão do QR do
   show. Sem "gerar novo código" por enquanto (só se alguém precisar).

## Contrato novo (rotas públicas novas; nenhuma existente muda)

- `GET /a/{codigo}` → redireciona para `/#/a/{codigo}`.
- `GET /api/publico/artistas/{codigo}` → `200 { nomeArtistico, fotoUrl,
  instagram, whatsapp, codigoDoShow | null, dataDoShow | null }`.
  Código desconhecido → `404`. Nunca devolve resenha, louvor ou karaokê, nem
  o id da conta.
- Privada `GET /api/artista/codigo-fixo` → cria se faltar e devolve
  `{ codigo }` (a conta vem do token).

## Testes (escritos antes, falhando pelo motivo esperado)

Servidor (SQLite real):
- código fixo nasce uma vez e se repete nas chamadas seguintes; é único;
- link abre o show em andamento antes do agendado;
- sem andamento, abre o agendado mais próximo; ignora data passada e encerrado;
- nunca devolve resenha, louvor nem karaokê; sem show → `codigoDoShow` nulo;
- código inexistente → 404; rota responde sem token;
- token de outro artista não alcança o código de ninguém (a privada só
  devolve o da própria conta);
- migração: rodar duas vezes não muda nada; perfis existentes ficam iguais;
- pedido em show agendado continua aceito (já passa, vira teste de proteção).

App:
- `#/a/CODIGO` com show abre a área do público daquele show;
- sem show mostra o perfil e "Nenhum show agendado agora";
- show agendado mostra "O show é em dd/mm";
- Montar setlist mostra "Pedidas para este show" só quando há pedidos,
  mais pedidas primeiro, e marca-las adiciona à setlist;
- "Meu QR fixo" mostra QR e link.

## Fora deste desenho

Cartaz com QR, agenda pública com todos os shows, seguir o artista, gerar
novo código fixo.

## Novidades

Entrada "Novo" no `dominio/novidades.dart` no mesmo push.
