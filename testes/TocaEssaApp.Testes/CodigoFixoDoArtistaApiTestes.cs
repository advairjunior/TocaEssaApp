using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Microsoft.Extensions.Logging;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Testes;

/// Rotas do QR fixo: a privada devolve o código da própria conta; as
/// públicas (novas, autorizadas em 2026-11-03) respondem sem token.
public sealed class CodigoFixoDoArtistaApiTestes
{
    [Fact]
    public async Task PublicoAbreOShowPeloCodigoFixoSemToken()
    {
        var banco = Path.Combine(Path.GetTempPath(), $"tocaessa-api-fixo-{Guid.NewGuid():N}.db");
        await using var fabrica = CriarFabrica(banco);
        using var dono = await CriarClienteArtista(fabrica, "dono@teste.com", "Advair");
        var hoje = DateOnly.FromDateTime(DateTime.UtcNow.AddDays(-1));
        var show = await CriarShow(dono, hoje.AddDays(30));
        var codigo = (await dono.GetFromJsonAsync<JsonElement>("/api/artista/codigo-fixo"))
            .GetProperty("codigo").GetString();
        using var publico = fabrica.CreateClient();

        var artista = await publico.GetFromJsonAsync<JsonElement>($"/api/publico/artistas/{codigo}");

        Assert.Equal("Advair", artista.GetProperty("nomeArtistico").GetString());
        Assert.Equal(show, artista.GetProperty("codigoDoShow").GetString());
        Assert.Equal(hoje.AddDays(30).ToString("yyyy-MM-dd"), artista.GetProperty("dataDoShow").GetString());
        Assert.False(artista.TryGetProperty("artistaId", out _));
    }

    [Fact]
    public async Task CodigoDesconhecidoResponde404()
    {
        var banco = Path.Combine(Path.GetTempPath(), $"tocaessa-api-fixo-{Guid.NewGuid():N}.db");
        await using var fabrica = CriarFabrica(banco);
        using var publico = fabrica.CreateClient();

        var resposta = await publico.GetAsync("/api/publico/artistas/ZZZZZZ");

        Assert.Equal(HttpStatusCode.NotFound, resposta.StatusCode);
    }

    [Fact]
    public async Task CodigoFixoPrivadoExigeToken()
    {
        var banco = Path.Combine(Path.GetTempPath(), $"tocaessa-api-fixo-{Guid.NewGuid():N}.db");
        await using var fabrica = CriarFabrica(banco);
        using var publico = fabrica.CreateClient();

        var resposta = await publico.GetAsync("/api/artista/codigo-fixo");

        Assert.Equal(HttpStatusCode.Unauthorized, resposta.StatusCode);
    }

    [Fact]
    public async Task LinkCurtoLevaAoApp()
    {
        var banco = Path.Combine(Path.GetTempPath(), $"tocaessa-api-fixo-{Guid.NewGuid():N}.db");
        await using var fabrica = CriarFabrica(banco);
        using var publico = fabrica.CreateClient(new WebApplicationFactoryClientOptions
        {
            AllowAutoRedirect = false
        });

        var resposta = await publico.GetAsync("/a/ABC234");

        Assert.Equal(HttpStatusCode.Redirect, resposta.StatusCode);
        Assert.Equal("/#/a/ABC234", resposta.Headers.Location!.OriginalString);
    }

    private static async Task<string> CriarShow(HttpClient dono, DateOnly data)
    {
        var resposta = await dono.PostAsJsonAsync("/api/apresentacoes", new
        {
            nome = "Sexta no bar", data = data.ToString("yyyy-MM-dd"), local = "Bar do Zé"
        });
        resposta.EnsureSuccessStatusCode();
        return (await resposta.Content.ReadFromJsonAsync<JsonElement>())
            .GetProperty("apresentacao").GetProperty("codigo").GetString()!;
    }

    private static WebApplicationFactory<Program> CriarFabrica(string banco) =>
        new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.ConfigureLogging(logging => logging.ClearProviders());
            builder.ConfigureAppConfiguration((_, configuracao) =>
                configuracao.AddInMemoryCollection(new Dictionary<string, string?>
                {
                    ["ConnectionStrings:DefaultConnection"] = banco,
                    ["Aplicacao:ArquivoBanco"] = banco,
                    ["Aplicacao:ArquivoDados"] = $"{banco}.json"
                }));
            builder.ConfigureServices(servicos =>
            {
                servicos.RemoveAll<RepositorioTocaEssa>();
                servicos.AddSingleton(new RepositorioTocaEssa(banco, $"{banco}.json"));
            });
        });

    private static async Task<HttpClient> CriarClienteArtista(
        WebApplicationFactory<Program> fabrica, string email, string nome)
    {
        var cliente = fabrica.CreateClient();
        var resposta = await cliente.PostAsJsonAsync(
            "/api/artista/contas", new { nome, email, senha = "senha123" });
        resposta.EnsureSuccessStatusCode();
        using var json = JsonDocument.Parse(await resposta.Content.ReadAsStringAsync());
        cliente.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue(
            "Bearer", json.RootElement.GetProperty("token").GetString());
        (await cliente.PutAsJsonAsync("/api/perfil-artistico", new { nomeArtistico = nome }))
            .EnsureSuccessStatusCode();
        return cliente;
    }
}
