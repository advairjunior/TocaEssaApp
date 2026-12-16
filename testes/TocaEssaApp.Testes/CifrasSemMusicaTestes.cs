using System.Net;
using System.Net.Http.Headers;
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

/// Cifras coladas que nenhuma música usa mais (o nome mudou, o cantor foi
/// escrito diferente): aparecem numa lista e voltam ligadas a uma música do
/// acervo, sem apagar nada.
public class CifrasSemMusicaTestes
{
    private const string Cifra = "G   D\nXote das meninas\nC   G\nXote da alegria\nAm\nfim";

    [Fact]
    public void ListaSoAsCifrasQueNenhumaMusicaUsa()
    {
        var (repo, token) = CriarConta();
        var acervo = repo.CriarRepertorio(token, "Forró");
        repo.AdicionarMusicaAoRepertorio(token, acervo.Id, "Asa Branca", "Luiz Gonzaga");
        repo.SalvarCifraEmTexto(token, "Asa Branca", "Luiz Gonzaga", "Cifra da Asa Branca");
        repo.SalvarCifraEmTexto(token, "Xote", null, Cifra);
        var show = repo.CriarApresentacao(token, "Bar", new DateOnly(2026, 12, 18), "Bar");
        repo.AdicionarMusicaAvulsaAoSetlist(token, show.Id, "Forró Avulso", null, null, null);
        repo.SalvarCifraEmTexto(token, "Forró Avulso", null, "Cifra avulsa");

        var semMusica = Assert.Single(repo.ListarCifrasSemMusica(token));

        Assert.Equal("Xote", semMusica.Musica);
        Assert.Null(semMusica.Artista);
        // O começo da cifra, para reconhecer qual é.
        Assert.Equal("G   D\nXote das meninas\nC   G", semMusica.Inicio);
    }

    [Fact]
    public void LigarLevaACifraParaAMusicaEContinuaDepoisDoReinicio()
    {
        var arquivo = Path.Combine(Path.GetTempPath(), $"tocaessa-sem-musica-{Guid.NewGuid():N}.db");
        try
        {
            var (repo, token) = CriarConta(arquivo);
            var acervo = repo.CriarRepertorio(token, "Forró");
            var poutPourri = repo.AdicionarMusicaAoRepertorio(token, acervo.Id, "Pout-pourri de Xote", null);
            repo.SalvarCifraEmTexto(token, "Xote", null, Cifra);
            var semMusica = Assert.Single(repo.ListarCifrasSemMusica(token));

            repo.LigarCifraAMusica(token, semMusica.Id, poutPourri.Id);

            Assert.Empty(repo.ListarCifrasSemMusica(token));
            var reaberto = new RepositorioTocaEssa(arquivo);
            Assert.Equal(Cifra, reaberto.ObterCifraDoArtista(token, "Pout-pourri de Xote", null).Texto);
            Assert.Null(reaberto.ObterCifraDoArtista(token, "Xote", null).Texto);
        }
        finally
        {
            SqliteConnection.ClearAllPools();
            foreach (var caminho in new[] { arquivo, $"{arquivo}-shm", $"{arquivo}-wal" })
                if (File.Exists(caminho)) File.Delete(caminho);
        }
    }

    [Fact]
    public void MusicaQueJaTemCifraNaoESobrescrita()
    {
        var (repo, token) = CriarConta();
        var acervo = repo.CriarRepertorio(token, "Forró");
        var asaBranca = repo.AdicionarMusicaAoRepertorio(token, acervo.Id, "Asa Branca", null);
        repo.SalvarCifraEmTexto(token, "Asa Branca", null, "Cifra da Asa Branca");
        repo.SalvarCifraEmTexto(token, "Xote", null, Cifra);
        var semMusica = Assert.Single(repo.ListarCifrasSemMusica(token));

        Assert.Throws<CifraJaExisteNaMusicaException>(
            () => repo.LigarCifraAMusica(token, semMusica.Id, asaBranca.Id));

        Assert.Equal("Cifra da Asa Branca", repo.ObterCifraDoArtista(token, "Asa Branca", null).Texto);
        Assert.Equal(Cifra, repo.ObterCifraDoArtista(token, "Xote", null).Texto);
    }

    [Fact]
    public void OutroArtistaNaoVeNemLigaACifra()
    {
        var (repo, tokenAna) = CriarConta();
        repo.SalvarCifraEmTexto(tokenAna, "Xote", null, Cifra);
        var cifraDaAna = Assert.Single(repo.ListarCifrasSemMusica(tokenAna));
        var tokenBia = repo.CriarContaArtista("Bia", "bia@artista.com", "senha").Token;
        var acervoDaBia = repo.CriarRepertorio(tokenBia, "Bia");
        var musicaDaBia = repo.AdicionarMusicaAoRepertorio(tokenBia, acervoDaBia.Id, "Outra", null);

        Assert.Empty(repo.ListarCifrasSemMusica(tokenBia));
        Assert.Throws<CifraDoArtistaNaoEncontradaException>(
            () => repo.LigarCifraAMusica(tokenBia, cifraDaAna.Id, musicaDaBia.Id));
        Assert.Equal(Cifra, repo.ObterCifraDoArtista(tokenAna, "Xote", null).Texto);
    }

    [Fact]
    public async Task RotasSaoDoArtistaEFuncionam()
    {
        var banco = Path.Combine(Path.GetTempPath(), $"tocaessa-api-sem-musica-{Guid.NewGuid():N}.db");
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
            var token = repo.CriarContaArtista("Ana", "ana@teste.com", "senha123").Token;
            var acervo = repo.CriarRepertorio(token, "Forró");
            var musica = repo.AdicionarMusicaAoRepertorio(token, acervo.Id, "Pout-pourri de Xote", null);
            var outra = repo.AdicionarMusicaAoRepertorio(token, acervo.Id, "Asa Branca", null);
            repo.SalvarCifraEmTexto(token, "Asa Branca", null, "Cifra da Asa Branca");
            repo.SalvarCifraEmTexto(token, "Xote", null, Cifra);
            using var ana = fabrica.CreateClient();
            ana.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);
            using var publico = fabrica.CreateClient();
            const string rota = "/api/artista/cifras/sem-musica";

            var lista = await ana.GetFromJsonAsync<CifraSemMusica[]>(rota);
            var cifra = Assert.Single(lista!);
            var jaTem = await ana.PutAsJsonAsync(
                $"/api/artista/cifras/{cifra.Id}/musica", new { musicaId = outra.Id });
            var ligada = await ana.PutAsJsonAsync(
                $"/api/artista/cifras/{cifra.Id}/musica", new { musicaId = musica.Id });

            Assert.Equal(HttpStatusCode.Unauthorized, (await publico.GetAsync(rota)).StatusCode);
            Assert.Equal(HttpStatusCode.Conflict, jaTem.StatusCode);
            Assert.Equal(HttpStatusCode.NoContent, ligada.StatusCode);
            Assert.Empty((await ana.GetFromJsonAsync<CifraSemMusica[]>(rota))!);
        }
        finally
        {
            SqliteConnection.ClearAllPools();
            foreach (var arquivo in new[] { banco, $"{banco}-shm", $"{banco}-wal", $"{banco}.json" })
                if (File.Exists(arquivo)) File.Delete(arquivo);
        }
    }

    private static (RepositorioTocaEssa Repo, string Token) CriarConta(string? arquivo = null)
    {
        var repo = new RepositorioTocaEssa(arquivo);
        var token = repo.CriarContaArtista("Ana", "ana@artista.com", "senha").Token;
        repo.SalvarPerfilDaConta(token, new SalvarPerfilArtistico("Ana", null));
        return (repo, token);
    }
}
