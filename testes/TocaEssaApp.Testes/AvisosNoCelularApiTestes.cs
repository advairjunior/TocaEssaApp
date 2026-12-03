using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Testes;

/// Rotas dos avisos no celular. As públicas são novas: a chave do servidor
/// e "me avisar quando tocar" no pedido; nenhuma rota antiga muda.
public sealed class AvisosNoCelularApiTestes : IAsyncLifetime
{
    private readonly string _banco =
        Path.Combine(Path.GetTempPath(), $"tocaessa-api-avisos-{Guid.NewGuid():N}.db");
    private readonly FilaDeAvisos _fila = new();
    private WebApplicationFactory<Program> _fabrica = null!;

    private static readonly object Celular = new
    {
        endpoint = "https://fcm.googleapis.com/fcm/send/abc",
        p256dh = "BCVxsr7N_eNgVRqvHtD0zTZsEc6-VV-JvLexhqUzORcxaOzi6-AYWXvTBHm4bjyPjs7Vd8pZGH6SRpkNtoIAiw4",
        auth = "BTBZMqHH6r4Tts7J_aSIgg",
    };

    public Task InitializeAsync()
    {
        _fabrica = new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.ConfigureLogging(logging => logging.ClearProviders());
            builder.ConfigureAppConfiguration((_, configuracao) =>
                configuracao.AddInMemoryCollection(new Dictionary<string, string?>
                {
                    ["ConnectionStrings:DefaultConnection"] = _banco,
                    ["Aplicacao:ArquivoBanco"] = _banco,
                    ["Aplicacao:ArquivoDados"] = $"{_banco}.json"
                }));
            builder.ConfigureServices(servicos =>
            {
                servicos.RemoveAll<RepositorioTocaEssa>();
                servicos.AddSingleton(new RepositorioTocaEssa(_banco, $"{_banco}.json", avisos: _fila));
                // Sem enviar de verdade: o teste lê a fila.
                servicos.RemoveAll<IHostedService>();
            });
        });
        return Task.CompletedTask;
    }

    public async Task DisposeAsync() => await _fabrica.DisposeAsync();

    [Fact]
    public async Task ChaveDoServidorRespondeSemToken()
    {
        using var publico = _fabrica.CreateClient();

        var resposta = await publico.GetFromJsonAsync<JsonElement>("/api/publico/avisos/chave");

        Assert.Equal(65, Base64Url.Ler(resposta.GetProperty("chave").GetString()!).Length);
    }

    [Fact]
    public async Task ArtistaInscritoRecebeOPedidoNovo()
    {
        using var dono = await CriarArtista();
        var codigo = await CriarShow(dono);

        var inscricao = await dono.PutAsJsonAsync("/api/artista/avisos", Celular);
        await CriarPedido(codigo);

        Assert.Equal(HttpStatusCode.NoContent, inscricao.StatusCode);
        Assert.True(_fila.TentarLer(out var aviso));
        Assert.Contains("Evidências", aviso!.Json);
    }

    [Fact]
    public async Task ArtistaCancelaOsAvisosDoCelular()
    {
        using var dono = await CriarArtista();
        var codigo = await CriarShow(dono);
        await dono.PutAsJsonAsync("/api/artista/avisos", Celular);

        var resposta = await dono.DeleteAsync(
            "/api/artista/avisos?endereco=" + Uri.EscapeDataString("https://fcm.googleapis.com/fcm/send/abc"));
        await CriarPedido(codigo);

        Assert.Equal(HttpStatusCode.NoContent, resposta.StatusCode);
        Assert.False(_fila.TentarLer(out _));
    }

    [Fact]
    public async Task InscricaoDoArtistaExigeToken()
    {
        using var publico = _fabrica.CreateClient();

        var resposta = await publico.PutAsJsonAsync("/api/artista/avisos", Celular);

        Assert.Equal(HttpStatusCode.Unauthorized, resposta.StatusCode);
    }

    [Fact]
    public async Task EnderecoForaDosServicosDePushResponde400()
    {
        using var dono = await CriarArtista();

        var resposta = await dono.PutAsJsonAsync("/api/artista/avisos",
            new { endpoint = "https://meu-servidor.com/x", p256dh = "x", auth = "y" });

        Assert.Equal(HttpStatusCode.BadRequest, resposta.StatusCode);
    }

    [Fact]
    public async Task PublicoPedeParaSerAvisadoSemToken()
    {
        using var dono = await CriarArtista();
        var codigo = await CriarShow(dono);
        var pedido = await CriarPedido(codigo);
        using var publico = _fabrica.CreateClient();

        var resposta = await publico.PostAsJsonAsync($"/api/publico/pedidos/{pedido}/avisos", Celular);
        var desconhecido = await publico.PostAsJsonAsync($"/api/publico/pedidos/{Guid.NewGuid()}/avisos", Celular);

        Assert.Equal(HttpStatusCode.NoContent, resposta.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, desconhecido.StatusCode);
    }

    [Fact]
    public void EnviadorDeAvisosRodaComOApp()
    {
        // O app de verdade, com o seu repositório: UseSetting chega antes de o
        // Program ler o caminho, e ele abre o banco deste teste, não o padrão.
        using var fabrica = new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.UseSetting("Aplicacao:ArquivoBanco", _banco);
            builder.UseSetting("Aplicacao:ArquivoDados", $"{_banco}.json");
        });

        var servicos = fabrica.Services.GetServices<IHostedService>().ToArray();
        Assert.Contains(servicos, servico => servico is EnviadorDeAvisos);
        Assert.Contains(servicos, servico => servico is AvisadorDoRelogio);
        Assert.Contains(servicos, servico => servico is EncerradorDeShowsEsquecidos);
    }

    private async Task<HttpClient> CriarArtista()
    {
        var cliente = _fabrica.CreateClient();
        var resposta = await cliente.PostAsJsonAsync("/api/artista/contas",
            new { nome = "Ana", email = $"{Guid.NewGuid():N}@teste.com", senha = "senha123" });
        resposta.EnsureSuccessStatusCode();
        using var json = JsonDocument.Parse(await resposta.Content.ReadAsStringAsync());
        cliente.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue(
            "Bearer", json.RootElement.GetProperty("token").GetString());
        (await cliente.PutAsJsonAsync("/api/perfil-artistico", new { nomeArtistico = "Ana" }))
            .EnsureSuccessStatusCode();
        return cliente;
    }

    private static async Task<string> CriarShow(HttpClient dono)
    {
        var resposta = await dono.PostAsJsonAsync("/api/apresentacoes", new
        {
            nome = "Sexta no bar", data = "2026-12-05", local = "Bar do Zé"
        });
        resposta.EnsureSuccessStatusCode();
        return (await resposta.Content.ReadFromJsonAsync<JsonElement>())
            .GetProperty("apresentacao").GetProperty("codigo").GetString()!;
    }

    private async Task<string> CriarPedido(string codigo)
    {
        using var publico = _fabrica.CreateClient();
        var resposta = await publico.PostAsJsonAsync($"/api/publico/apresentacoes/{codigo}/pedidos",
            new { musica = "Evidências", nomeSolicitante = "Carla" });
        resposta.EnsureSuccessStatusCode();
        return (await resposta.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("id").GetString()!;
    }
}
