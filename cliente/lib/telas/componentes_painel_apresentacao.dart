part of 'painel_do_artista.dart';

/// Faixa abaixo do título com os controles principais do show.
class _BarraStatusApresentacao extends StatelessWidget
    implements PreferredSizeWidget {
  const _BarraStatusApresentacao({
    required this.apresentacao,
    required this.salvando,
    required this.alterarPedidos,
    required this.alterarStatus,
  });

  final Apresentacao apresentacao;
  final bool salvando;
  final VoidCallback alterarPedidos;
  final ValueChanged<StatusApresentacao> alterarStatus;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        EspacoTocaEssa.base,
        0,
        EspacoTocaEssa.base,
        EspacoTocaEssa.pequeno,
      ),
      child: Row(
        children: [
          Tooltip(
            message: 'Receber pedidos',
            child: Switch(
              value: apresentacao.pedidosAbertos,
              onChanged: salvando ? null : (_) => alterarPedidos(),
            ),
          ),
          const SizedBox(width: EspacoTocaEssa.pequeno),
          Expanded(
            child: Text(
              apresentacao.pedidosAbertos
                  ? 'Recebendo pedidos'
                  : 'Pedidos pausados',
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(color: CoresTocaEssa.textoSecundario),
            ),
          ),
          const SizedBox(width: EspacoTocaEssa.pequeno),
          _BotaoDoShow(
            apresentacao: apresentacao,
            salvando: salvando,
            alterarStatus: alterarStatus,
          ),
        ],
      ),
    );
  }
}

/// Iniciar (show agendado) ou Encerrar (show ao vivo). Fica na faixa de
/// pedidos ou, no louvor, que não tem pedidos, na barra do topo.
class _BotaoDoShow extends StatelessWidget {
  const _BotaoDoShow({
    required this.apresentacao,
    required this.salvando,
    required this.alterarStatus,
  });

  final Apresentacao apresentacao;
  final bool salvando;
  final ValueChanged<StatusApresentacao> alterarStatus;

  @override
  Widget build(BuildContext context) {
    final agendada = apresentacao.status == StatusApresentacao.agendada;
    final acao = salvando
        ? null
        : () => alterarStatus(agendada
            ? StatusApresentacao.emAndamento
            : StatusApresentacao.encerrada);
    if (agendada) {
      return FilledButton(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: EspacoTocaEssa.base),
        ),
        onPressed: acao,
        child: const Text('Iniciar'),
      );
    }
    // No meio do show, discreto: não chama o olho a cada aba (e ainda pede
    // confirmação), como no cartão Ao vivo do início.
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: CoresTocaEssa.textoSecundario,
        minimumSize: const Size(0, 44),
      ),
      onPressed: acao,
      icon: const Icon(Icons.stop_circle_outlined, size: 20),
      label: const Text('Encerrar'),
    );
  }
}

/// Título da apresentação com o status logo abaixo do nome.
class _TituloApresentacao extends StatelessWidget {
  const _TituloApresentacao({required this.apresentacao});
  final Apresentacao apresentacao;

  @override
  Widget build(BuildContext context) {
    final (rotulo, cor) = switch (apresentacao.status) {
      StatusApresentacao.emAndamento => ('Ao vivo', CoresTocaEssa.rosa),
      StatusApresentacao.agendada => ('Agendada', CoresTocaEssa.roxoClaro),
      StatusApresentacao.encerrada => (
          'Encerrada',
          CoresTocaEssa.textoSecundario
        ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(apresentacao.nome, overflow: TextOverflow.ellipsis),
        Row(
          children: [
            if (apresentacao.status == StatusApresentacao.emAndamento)
              const PontoAoVivo(tamanho: 7)
            else
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
              ),
            const SizedBox(width: EspacoTocaEssa.pequeno - 2),
            Flexible(
              child: Text(
                rotulo,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(color: cor),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LinhaDetalhe extends StatelessWidget {
  const _LinhaDetalhe({
    required this.icone,
    required this.rotulo,
    required this.valor,
    this.destaque = false,
    this.tocar,
  });

  final IconData icone;
  final String rotulo;
  final String valor;
  final bool destaque;
  final VoidCallback? tocar;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return InkWell(
      onTap: tocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: EspacoTocaEssa.base,
          vertical: EspacoTocaEssa.base - 2,
        ),
        child: Row(
          children: [
            Icon(icone, size: 20, color: CoresTocaEssa.roxoClaro),
            const SizedBox(width: EspacoTocaEssa.base),
            Text(
              rotulo,
              style: texto.bodyMedium
                  ?.copyWith(color: CoresTocaEssa.textoSecundario),
            ),
            const SizedBox(width: EspacoTocaEssa.base),
            Expanded(
              child: Text(
                valor,
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                style: destaque
                    ? texto.titleMedium?.copyWith(
                        color: CoresTocaEssa.roxoClaro,
                        letterSpacing: 2,
                      )
                    : texto.bodyLarge,
              ),
            ),
            if (tocar != null) ...[
              const SizedBox(width: EspacoTocaEssa.mini),
              const Icon(Icons.chevron_right_rounded,
                  color: CoresTocaEssa.textoSecundario),
            ],
          ],
        ),
      ),
    );
  }
}
