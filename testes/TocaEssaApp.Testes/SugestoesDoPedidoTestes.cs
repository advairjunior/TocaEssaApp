using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Data.Sqlite;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Microsoft.Extensions.Logging;
using TocaEssaApp.Api.Dominio;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Testes;

/// Músicas do acervo do artista sugeridas ao público enquanto ele digita o
/// pedido: o pedido já chega com o nome cadastrado.
public class SugestoesDoPedidoTestes
{
    [Fact]
    public void SugereOAcervoDoArtistaDoShowSemRepetirEmOrdemDeTitulo()
    {
        var repo = new RepositorioTocaEssa();
        var token = CriarArtista(repo, "ana@artista.com");
        var show = repo.CriarApresentacao(token, "Bar", new DateOnly(2026, 12, 18), "Bar");
        var barzinho = repo.CriarRepertorio(token, "Barzinho");
        var sertanejo = repo.CriarRepertorio(token, "Sertanejo");
        repo.AdicionarMusicaAoRepertorio(token, barzinho.Id, "Velha Infância", "Tribalistas");
        repo.AdicionarMusicaAoRepertorio(token, sertanejo.Id, "Evidências", "Chitãozinho & Xororó");
        repo.AdicionarMusicaAoRepertorio(token, barzinho.Id, "evidencias", "Chitaozinho & Xororo");

        var sugestoes = repo.ListarSugestoesDoPedido(show.Codigo.ToLowerInvariant());

        Assert.Equal(
            [("Evidências", (string?)"Chitãozinho & Xororó"), ("Velha Infância", "Tribalistas")],
            sugestoes.Select(s => (s.Titulo, s.Artista)));
    }

    [Fact]
    public void AcervoDeOutroArtistaNaoAparece()
    {
        var repo = new RepositorioTocaEssa();
        var tokenAna = CriarArtista(repo, "ana@artista.com");
        var tokenBia = CriarArtista(repo, "bia@artista.com");
        var showDaAna = repo.CriarApresentacao(tokenAna, "Ana", new DateOnly(2026, 12, 18), "Bar");
        var acervoDaBia = repo.CriarRepertorio(tokenBia, "Segredos");
        repo.AdicionarMusicaAoRepertorio(tokenBia, acervoDaBia.Id, "Segredo", null);

        Assert.Empty(repo.ListarSugestoesDoPedido(showDaAna.Codigo));
    }

    [Fact]
    public void LouvorNaoSugereOAcervo()
    {
        var repo = new RepositorioTocaEssa();
        var token = CriarArtista(repo, "ana@artista.com");
        var louvor = repo.CriarApresentacao(
            token, "Culto", new DateOnly(2026, 12, 20), "Igreja", TipoApresentacao.Louvor);
        var acervo = repo.CriarRepertorio(token, "Hinos");
        repo.AdicionarMusicaAoRepertorio(token, acervo.Id, "Grandioso És Tu", null);

        Assert.Empty(repo.ListarSugestoesDoPedido(louvor.Codigo));
    }

    [Fact]
    public void ShowInexistenteNaoEncontrado()
    {
        var repo = new RepositorioTocaEssa();

        Assert.Throws<ApresentacaoNaoEncontradaException>(
            () => repo.ListarSugestoesDoPedido("NAOEXISTE"));
    }

    [Fact]
    public async Task RotaPublicaRespondeSemToken()
    {
        var banco = Path.Combine(Path.GetTempPath(), $"tocaessa-api-sugestoes-{Guid.NewGuid():N}.db");
        try
        {
            await using var fabrica = new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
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
            var repo = fabrica.Services.GetRequiredService<RepositorioTocaEssa>();
            var token = CriarArtista(repo, "ana@teste.com");
            var show = repo.CriarApresentacao(token, "Bar", new DateOnly(2026, 12, 18), "Bar");
            var acervo = repo.CriarRepertorio(token, "Barzinho");
            repo.AdicionarMusicaAoRepertorio(token, acervo.Id, "Evidências", "Chitãozinho & Xororó");
            using var publico = fabrica.CreateClient();

            var sugestoes = await publico.GetFromJsonAsync<SugestaoDePedido[]>(
                $"/api/publico/apresentacoes/{show.Codigo}/sugestoes");
            var naoExiste = await publico.GetAsync("/api/publico/apresentacoes/NAOEXISTE/sugestoes");

            Assert.Equal("Evidências", Assert.Single(sugestoes!).Titulo);
            Assert.Equal(HttpStatusCode.NotFound, naoExiste.StatusCode);
        }
        finally
        {
            SqliteConnection.ClearAllPools();
            foreach (var arquivo in new[] { banco, $"{banco}-shm", $"{banco}-wal", $"{banco}.json" })
                if (File.Exists(arquivo)) File.Delete(arquivo);
        }
    }

    private static string CriarArtista(RepositorioTocaEssa repo, string email)
    {
        var token = repo.CriarContaArtista("Artista", email, "senha123").Token;
        repo.SalvarPerfilDaConta(token, new SalvarPerfilArtistico("Artista", null));
        return token;
    }
}
