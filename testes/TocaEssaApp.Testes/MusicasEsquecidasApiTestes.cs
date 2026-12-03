using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Data.Sqlite;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Microsoft.Extensions.Logging;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Testes;

/// Rota privada nova: as músicas esquecidas do acervo de quem tem o token.
public sealed class MusicasEsquecidasApiTestes : IAsyncLifetime
{
    private readonly string _banco =
        Path.Combine(Path.GetTempPath(), $"tocaessa-api-esquecidas-{Guid.NewGuid():N}.db");
    private WebApplicationFactory<Program> _fabrica = null!;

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
                servicos.AddSingleton(new RepositorioTocaEssa(_banco, $"{_banco}.json"));
            });
        });
        return Task.CompletedTask;
    }

    public async Task DisposeAsync()
    {
        await _fabrica.DisposeAsync();
        SqliteConnection.ClearAllPools();
        foreach (var sufixo in new[] { "", "-shm", "-wal", ".json" })
            if (File.Exists(_banco + sufixo)) File.Delete(_banco + sufixo);
    }

    [Fact]
    public async Task SemTokenNaoResponde()
    {
        using var publico = _fabrica.CreateClient();

        var resposta = await publico.GetAsync("/api/artista/musicas-esquecidas");

        Assert.Equal(HttpStatusCode.Unauthorized, resposta.StatusCode);
    }

    [Fact]
    public async Task MusicaTocadaHaMesesVoltaComADataSoParaODono()
    {
        using var dono = await CriarArtista();
        var repertorio = (await (await dono.PostAsJsonAsync("/api/artista/repertorios",
            new { nome = "Sertanejo" })).Content.ReadFromJsonAsync<JsonElement>())
            .GetProperty("id").GetString();
        var show = (await (await dono.PostAsJsonAsync("/api/apresentacoes",
                new { nome = "Janeiro", data = "2026-01-10", local = "Bar" }))
            .Content.ReadFromJsonAsync<JsonElement>())
            .GetProperty("apresentacao").GetProperty("id").GetString();
        var setlist = await (await dono.PostAsJsonAsync($"/api/apresentacoes/{show}/setlist/avulsa",
            new { titulo = "Evidências", repertorioId = repertorio })).Content.ReadFromJsonAsync<JsonElement>();
        var item = setlist.EnumerateArray().Single().GetProperty("id").GetString();
        (await dono.PatchAsJsonAsync($"/api/apresentacoes/{show}/setlist/{item}/tocada",
            new { tocada = true })).EnsureSuccessStatusCode();

        var esquecidas = await dono.GetFromJsonAsync<JsonElement>("/api/artista/musicas-esquecidas");

        var musica = esquecidas.EnumerateArray().Single();
        Assert.Equal("Evidências", musica.GetProperty("titulo").GetString());
        Assert.Equal("2026-01-10", musica.GetProperty("ultimaVez").GetString());
        Assert.True(musica.TryGetProperty("musicaId", out _));

        using var outro = await CriarArtista();
        Assert.Empty((await outro.GetFromJsonAsync<JsonElement>("/api/artista/musicas-esquecidas"))
            .EnumerateArray());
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
}
