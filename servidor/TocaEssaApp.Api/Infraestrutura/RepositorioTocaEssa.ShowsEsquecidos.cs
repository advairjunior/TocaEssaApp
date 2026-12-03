using TocaEssaApp.Api.Dominio;

namespace TocaEssaApp.Api.Infraestrutura;

public sealed partial class RepositorioTocaEssa
{
    // Sem nada acontecendo por este tempo depois do fim previsto, o show
    // ficou aberto por esquecimento.
    private static readonly TimeSpan FolgaDoShowEsquecido = TimeSpan.FromHours(3);
    // Sem horas contratadas, o fim previsto é este tempo depois do início.
    private static readonly TimeSpan DuracaoSemContrato = TimeSpan.FromHours(4);

    /// Encerra os shows em andamento esquecidos abertos. O fim gravado é o
    /// provável (contrato ou último pedido), não a hora em que o servidor
    /// percebeu: o ritmo médio e a retrospectiva não contam a madrugada.
    internal int EncerrarShowsEsquecidos()
    {
        lock (_sincronizacao)
        {
            var agora = Agora();
            var esquecidos = _apresentacoes
                .Where(par => par.Value.Status == StatusApresentacao.EmAndamento)
                .Select(par => (par.Key, Show: par.Value, Fim: FimProvavel(par.Value.Id)))
                .Where(item => item.Fim is { } fim &&
                               agora - fim.Prazo > FolgaDoShowEsquecido)
                .ToArray();
            foreach (var (chave, show, fim) in esquecidos)
            {
                _apresentacoes[chave] = show with
                {
                    Status = StatusApresentacao.Encerrada,
                    PedidosAbertos = false
                };
                _relogios[show.Id] = RelogioEncerradoEm(show.Id, fim!.Value.Fim);
            }
            if (esquecidos.Length > 0) SalvarEstado();
            return esquecidos.Length;
        }
    }

    /// Prazo: o que vier por último entre o fim previsto e a última
    /// atividade. Fim: o contrato, ou o último pedido se veio depois dele.
    private (DateTimeOffset Prazo, DateTimeOffset Fim)? FimProvavel(Guid apresentacaoId)
    {
        var estado = EstadoDoRelogioDe(apresentacaoId);
        if (estado.IniciadaEm is not { } inicio) return null;
        var atividade = UltimaAtividade(apresentacaoId, estado, inicio);
        DateTimeOffset? contrato = estado.DuracaoContratadaMinutos is { } minutos
            ? inicio.AddMinutes(minutos)
            : null;
        var previsto = contrato ?? inicio + DuracaoSemContrato;
        return (Maior(previsto, atividade), Maior(contrato ?? atividade, atividade));
    }

    private DateTimeOffset UltimaAtividade(
        Guid apresentacaoId, EstadoDoRelogio estado, DateTimeOffset inicio)
    {
        var ultima = Maior(inicio, estado.EmIntervaloDesde ?? inicio);
        foreach (var pedido in _pedidos.Values)
            if (pedido.ApresentacaoId == apresentacaoId) ultima = Maior(ultima, pedido.CriadoEm);
        return ultima;
    }

    private EstadoDoRelogio RelogioEncerradoEm(Guid apresentacaoId, DateTimeOffset fim)
    {
        var estado = EstadoDoRelogioDe(apresentacaoId);
        var parado = estado.EmIntervaloDesde is { } desde
            ? (int)Math.Max(0, (fim - desde).TotalSeconds)
            : 0;
        return estado with
        {
            EmIntervaloDesde = null,
            SegundosEmIntervalo = estado.SegundosEmIntervalo + parado,
            EncerradaEm = fim
        };
    }

    private static DateTimeOffset Maior(DateTimeOffset a, DateTimeOffset b) => a > b ? a : b;
}
