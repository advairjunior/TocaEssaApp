using System.Collections.Concurrent;
using TocaEssaApp.Api.Dominio;

namespace TocaEssaApp.Api.Infraestrutura;

public sealed partial class RepositorioTocaEssa
{
    // Marcos do tempo contratado, do mais cedo ao mais tarde: minutos que
    // faltam, título e texto do aviso.
    private static readonly (int Minutos, string Titulo, string Texto)[] MarcosDoRelogio =
    [
        (30, "Faltam 30 min", "hora de pensar nas últimas músicas"),
        (10, "Faltam 10 min", "as últimas músicas"),
        (0, "Acabou o tempo contratado", "o tempo do contrato terminou"),
    ];

    // Marco que chegou há mais que isto não avisa atrasado (servidor que
    // acordou no meio do show).
    private static readonly TimeSpan ValidadeDoMarco = TimeSpan.FromMinutes(5);

    // Show → minutos do último marco já tratado. Na memória: depois de um
    // reinício, só o marco ainda válido avisa de novo.
    private readonly ConcurrentDictionary<Guid, int> _marcosAvisados = new();

    /// Chamado a cada minuto em segundo plano: avisa o dono e os músicos da
    /// noite quando o show em andamento chega a um marco do contrato.
    internal void AvisarMarcosDoRelogio()
    {
        if (_avisos is null) return;
        lock (_sincronizacao)
        {
            foreach (var show in _apresentacoes.Values
                         .Where(item => item.Status == StatusApresentacao.EmAndamento))
                AvisarMarcoDoShow(show);
        }
    }

    private void AvisarMarcoDoShow(Apresentacao show)
    {
        if (TempoQueFalta(show.Id) is not { } falta) return;
        var marco = MarcosDoRelogio.LastOrDefault(item => falta <= TimeSpan.FromMinutes(item.Minutos));
        if (marco.Titulo is null) return;
        var jaTratado = _marcosAvisados.TryGetValue(show.Id, out var anterior) && anterior <= marco.Minutos;
        _marcosAvisados[show.Id] = marco.Minutos;
        if (jaTratado || falta <= TimeSpan.FromMinutes(marco.Minutos) - ValidadeDoMarco) return;
        Enfileirar(InscricoesDosArtistasDaNoite(show), new
        {
            titulo = $"{marco.Titulo} · {show.Nome}",
            texto = $"No relógio do show: {marco.Texto}.",
            abrir = "./#/artista",
            marca = $"relogio-{show.Codigo}",
        });
    }

    /// Quanto falta do contrato, como no relógio do app (com o intervalo
    /// pausando, o tempo parado não conta); nulo sem contrato ou sem início.
    private TimeSpan? TempoQueFalta(Guid apresentacaoId)
    {
        var estado = EstadoDoRelogioDe(apresentacaoId);
        if (estado is not { DuracaoContratadaMinutos: { } minutos, IniciadaEm: { } inicio }) return null;
        var agora = Agora();
        var contado = agora - inicio;
        if (estado.IntervaloPausaRelogio)
            contado -= TimeSpan.FromSeconds(estado.SegundosEmIntervalo) +
                       (estado.EmIntervaloDesde is { } desde ? agora - desde : TimeSpan.Zero);
        return TimeSpan.FromMinutes(minutos) - contado;
    }
}
