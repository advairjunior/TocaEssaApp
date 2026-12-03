using System.Net;
using System.Net.Http.Headers;
using System.Text;
using System.Threading.Channels;

namespace TocaEssaApp.Api.Infraestrutura;

public sealed record AvisoNoCelular(string Endereco, string ChavePublica, string Autenticacao, string Json);

/// Avisos esperando envio. O repositório só enfileira (dentro do lock, sem
/// rede); o EnviadorDeAvisos manda. Cheia, a fila descarta o mais velho.
public sealed class FilaDeAvisos
{
    private readonly Channel<AvisoNoCelular> _canal = Channel.CreateBounded<AvisoNoCelular>(
        new BoundedChannelOptions(1000) { FullMode = BoundedChannelFullMode.DropOldest });

    public void Enfileirar(AvisoNoCelular aviso) => _canal.Writer.TryWrite(aviso);

    public bool TentarLer(out AvisoNoCelular? aviso) => _canal.Reader.TryRead(out aviso);

    public IAsyncEnumerable<AvisoNoCelular> LerTodos(CancellationToken cancelamento) =>
        _canal.Reader.ReadAllAsync(cancelamento);
}

/// Manda cada aviso ao serviço de push do celular. Falha de um aviso não
/// derruba os outros; inscrição que acabou (404/410) é apagada.
public sealed class EnviadorDeAvisos(
    FilaDeAvisos fila,
    RepositorioTocaEssa repositorio,
    HttpClient http,
    ILogger<EnviadorDeAvisos> registro) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken cancelamento)
    {
        await foreach (var aviso in fila.LerTodos(cancelamento))
        {
            try
            {
                await Enviar(aviso, cancelamento);
            }
            catch (Exception erro) when (erro is not OperationCanceledException)
            {
                registro.LogWarning("Aviso no celular não enviado: {Erro}", erro.Message);
            }
        }
    }

    private async Task Enviar(AvisoNoCelular aviso, CancellationToken cancelamento)
    {
        var endereco = new Uri(aviso.Endereco);
        using var chave = repositorio.ObterChaveDeAssinaturaDosAvisos();
        var corpo = CriptografiaDoPush.Cifrar(Encoding.UTF8.GetBytes(aviso.Json),
            Base64Url.Ler(aviso.ChavePublica), Base64Url.Ler(aviso.Autenticacao));
        using var pedido = new HttpRequestMessage(HttpMethod.Post, endereco)
        {
            Content = new ByteArrayContent(corpo),
        };
        pedido.Content.Headers.ContentType = new MediaTypeHeaderValue("application/octet-stream");
        pedido.Content.Headers.ContentEncoding.Add("aes128gcm");
        pedido.Headers.TryAddWithoutValidation("Authorization",
            CriptografiaDoPush.AutorizacaoVapid(endereco, chave, DateTimeOffset.UtcNow));
        // Aviso de show perde o sentido depois de uma hora.
        pedido.Headers.Add("TTL", "3600");
        pedido.Headers.Add("Urgency", "high");

        using var resposta = await http.SendAsync(pedido, cancelamento);
        if (resposta.StatusCode is HttpStatusCode.NotFound or HttpStatusCode.Gone)
            repositorio.RemoverInscricaoDosAvisos(aviso.Endereco);
        else if (!resposta.IsSuccessStatusCode)
            registro.LogWarning("Serviço de push respondeu {Status}", (int)resposta.StatusCode);
    }
}
