using Microsoft.Data.Sqlite;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Testes;

/// A cifra colada é guardada pelo nome da música: renomear a música no
/// acervo leva a cifra (e o link do site) para o nome novo.
public class CifraAoRenomearMusicaTestes
{
    private const string Cifra = "G   D\nXote das meninas\nC   G\nXote da alegria";
    private const string NomeNovo = "Pout-pourri: Xote das Meninas / Xote da Alegria / Asa Branca";

    [Fact]
    public void RenomearLevaACifraColadaEOLinkParaONomeNovo()
    {
        var (repo, token) = CriarConta();
        var (repertorioId, musicaId) = MusicaNoAcervo(repo, token, "Xote");
        repo.SalvarCifraEmTexto(token, "Xote", null, Cifra);
        repo.SalvarCifraDoArtista(token, "Xote", null, "https://www.cifraclub.com.br/x/xote/");

        repo.EditarMusicaDoRepertorio(token, repertorioId, musicaId, NomeNovo, "Trio Nordestino", null);

        var novo = repo.ObterCifraDoArtista(token, NomeNovo, "Trio Nordestino");
        Assert.Equal(Cifra, novo.Texto);
        Assert.Equal("https://www.cifraclub.com.br/x/xote/", novo.Cifra?.Url);
        // Ninguém mais se chama "Xote": a cifra não fica duplicada no nome velho.
        Assert.Null(repo.ObterCifraDoArtista(token, "Xote", null).Texto);
    }

    [Fact]
    public void CifraMovidaSobreviveAoReinicio()
    {
        var arquivo = Path.Combine(Path.GetTempPath(), $"tocaessa-renomear-{Guid.NewGuid():N}.db");
        try
        {
            var (repo, token) = CriarConta(arquivo);
            var (repertorioId, musicaId) = MusicaNoAcervo(repo, token, "Xote");
            repo.SalvarCifraEmTexto(token, "Xote", null, Cifra);

            repo.EditarMusicaDoRepertorio(token, repertorioId, musicaId, NomeNovo, null, null);

            var reaberto = new RepositorioTocaEssa(arquivo);
            Assert.Equal(Cifra, reaberto.ObterCifraDoArtista(token, NomeNovo, null).Texto);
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
    public void OutraMusicaComONomeVelhoContinuaComACifra()
    {
        var (repo, token) = CriarConta();
        var (repertorioId, musicaId) = MusicaNoAcervo(repo, token, "Xote");
        var outro = repo.CriarRepertorio(token, "Forró");
        repo.AdicionarMusicaAoRepertorio(token, outro.Id, "Xote", null);
        repo.SalvarCifraEmTexto(token, "Xote", null, Cifra);

        repo.EditarMusicaDoRepertorio(token, repertorioId, musicaId, NomeNovo, null, null);

        Assert.Equal(Cifra, repo.ObterCifraDoArtista(token, NomeNovo, null).Texto);
        Assert.Equal(Cifra, repo.ObterCifraDoArtista(token, "Xote", null).Texto);
    }

    [Fact]
    public void NomeNovoQueJaTemCifraNaoESobrescrito()
    {
        var (repo, token) = CriarConta();
        var (repertorioId, musicaId) = MusicaNoAcervo(repo, token, "Xote");
        repo.SalvarCifraEmTexto(token, "Xote", null, Cifra);
        repo.SalvarCifraEmTexto(token, "Asa Branca", null, "Cifra da Asa Branca");

        repo.EditarMusicaDoRepertorio(token, repertorioId, musicaId, "Asa Branca", null, null);

        Assert.Equal("Cifra da Asa Branca", repo.ObterCifraDoArtista(token, "Asa Branca", null).Texto);
        // A do nome velho fica onde estava, sem se perder.
        Assert.Equal(Cifra, repo.ObterCifraDoArtista(token, "Xote", null).Texto);
    }

    [Fact]
    public void SoMudarOTomNaoMexeNaCifra()
    {
        var (repo, token) = CriarConta();
        var (repertorioId, musicaId) = MusicaNoAcervo(repo, token, "Xote");
        repo.SalvarCifraEmTexto(token, "Xote", null, Cifra);

        repo.EditarMusicaDoRepertorio(token, repertorioId, musicaId, "Xote", null, "A");

        Assert.Equal(Cifra, repo.ObterCifraDoArtista(token, "Xote", null).Texto);
    }

    private static (Guid RepertorioId, Guid MusicaId) MusicaNoAcervo(
        RepositorioTocaEssa repo, string token, string titulo)
    {
        var repertorio = repo.CriarRepertorio(token, "Barzinho");
        var musica = repo.AdicionarMusicaAoRepertorio(token, repertorio.Id, titulo, null);
        return (repertorio.Id, musica.Id);
    }

    private static (RepositorioTocaEssa Repo, string Token) CriarConta(string? arquivo = null)
    {
        var repo = new RepositorioTocaEssa(arquivo);
        return (repo, repo.CriarContaArtista("Ana", "ana@artista.com", "senha").Token);
    }
}
