namespace TocaEssaApp.Api.Infraestrutura;

/// Confere ao subir o servidor (o Render acorda dormindo) e depois a cada
/// [intervalo] se algum show ficou aberto por esquecimento.
public sealed class EncerradorDeShowsEsquecidos(
    RepositorioTocaEssa repositorio,
    TimeSpan intervalo,
    ILogger<EncerradorDeShowsEsquecidos> registro) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken parar)
    {
        using var relogio = new PeriodicTimer(intervalo);
        do
        {
            try
            {
                var encerrados = repositorio.EncerrarShowsEsquecidos();
                if (encerrados > 0)
                    registro.LogInformation("{Quantos} show(s) esquecido(s) encerrado(s).", encerrados);
            }
            catch (Exception erro)
            {
                registro.LogWarning(erro, "Não deu para conferir os shows esquecidos.");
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
