namespace TocaEssaApp.Api.Infraestrutura;

/// Roda [tarefa] ao subir o servidor (o Render acorda dormindo) e depois a
/// cada [intervalo]. Erro numa rodada fica no log e não para as próximas.
public abstract class TarefaPeriodica(TimeSpan intervalo, ILogger registro) : BackgroundService
{
    protected abstract void Rodar();

    protected override async Task ExecuteAsync(CancellationToken parar)
    {
        using var relogio = new PeriodicTimer(intervalo);
        do
        {
            try
            {
                Rodar();
            }
            catch (Exception erro)
            {
                registro.LogWarning(erro, "Falhou a tarefa periódica {Tarefa}.", GetType().Name);
            }
        } while (await EsperarProxima(relogio, parar));
    }

    private static async Task<bool> EsperarProxima(PeriodicTimer relogio, CancellationToken parar)
    {
        try
        {
            return await relogio.WaitForNextTickAsync(parar);
        }
        catch (OperationCanceledException)
        {
            return false;
        }
    }
}

/// Show esquecido aberto encerra sozinho, 3 h depois do fim previsto.
public sealed class EncerradorDeShowsEsquecidos(
    RepositorioTocaEssa repositorio,
    TimeSpan intervalo,
    ILogger<EncerradorDeShowsEsquecidos> registro) : TarefaPeriodica(intervalo, registro)
{
    protected override void Rodar()
    {
        var encerrados = repositorio.EncerrarShowsEsquecidos();
        if (encerrados > 0)
            registro.LogInformation("{Quantos} show(s) esquecido(s) encerrado(s).", encerrados);
    }
}

/// Avisos do relógio no celular: faltam 30 min, 10 min e fim do contrato.
public sealed class AvisadorDoRelogio(
    RepositorioTocaEssa repositorio,
    TimeSpan intervalo,
    ILogger<AvisadorDoRelogio> registro) : TarefaPeriodica(intervalo, registro)
{
    protected override void Rodar() => repositorio.AvisarMarcosDoRelogio();
}
