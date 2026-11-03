using TocaEssaApp.Api.Dominio;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Testes;

/// O QR fixo do artista: um código que nunca muda e abre o show de hoje
/// ou o próximo. Só shows do tipo Pública; resenha, louvor e karaokê têm o
/// próprio convite.
public sealed class CodigoFixoDoArtistaTestes
{
    private static readonly DateOnly Hoje = new(2026, 11, 3);

    [Fact]
    public void CodigoFixoNasceUmaVezENaoMuda()
    {
        var repo = new RepositorioTocaEssa();
        var advair = CriarArtista(repo, "Advair");
        var bia = CriarArtista(repo, "Bia");

        var primeiro = repo.ObterCodigoFixo(advair);

        Assert.Equal(6, primeiro.Length);
        Assert.Equal(primeiro, repo.ObterCodigoFixo(advair));
        Assert.NotEqual(primeiro, repo.ObterCodigoFixo(bia));
    }

    [Fact]
    public void CodigoFixoSobreviveAoReiniciar()
    {
        var arquivo = Path.Combine(Path.GetTempPath(), $"tocaessa-codigo-fixo-{Guid.NewGuid():N}.db");
        try
        {
            var repo = new RepositorioTocaEssa(arquivo);
            var token = CriarArtista(repo, "Advair");
            var codigo = repo.ObterCodigoFixo(token);

            var reiniciado = new RepositorioTocaEssa(arquivo);
            _ = new RepositorioTocaEssa(arquivo);

            Assert.Equal(codigo, reiniciado.ObterCodigoFixo(token));
            Assert.Equal("Advair", reiniciado.ObterArtistaPeloCodigoFixo(codigo, Hoje)!.NomeArtistico);
        }
        finally
        {
            Microsoft.Data.Sqlite.SqliteConnection.ClearAllPools();
            File.Delete(arquivo);
        }
    }

    [Fact]
    public void AbreOShowEmAndamentoAntesDoAgendado()
    {
        var repo = new RepositorioTocaEssa();
        var token = CriarArtista(repo, "Advair");
        CriarShow(repo, token, "Amanhã", Hoje.AddDays(1));
        var agora = CriarShow(repo, token, "Ontem e ainda tocando", Hoje.AddDays(-1));
        repo.AlterarStatusApresentacao(token, agora.Id, StatusApresentacao.EmAndamento);

        var artista = repo.ObterArtistaPeloCodigoFixo(repo.ObterCodigoFixo(token), Hoje)!;

        Assert.Equal(agora.Codigo, artista.CodigoDoShow);
        Assert.Equal(agora.Data, artista.DataDoShow);
    }

    [Fact]
    public void SemShowEmAndamentoAbreOAgendadoMaisProximo()
    {
        var repo = new RepositorioTocaEssa();
        var token = CriarArtista(repo, "Advair");
        CriarShow(repo, token, "Esqueceu de encerrar", Hoje.AddDays(-2));
        CriarShow(repo, token, "Daqui a uma semana", Hoje.AddDays(7));
        var proximo = CriarShow(repo, token, "Hoje", Hoje);
        var encerrado = CriarShow(repo, token, "Encerrado hoje", Hoje);
        repo.AlterarStatusApresentacao(token, encerrado.Id, StatusApresentacao.Encerrada);

        var artista = repo.ObterArtistaPeloCodigoFixo(repo.ObterCodigoFixo(token), Hoje)!;

        Assert.Equal(proximo.Codigo, artista.CodigoDoShow);
    }

    [Theory]
    [InlineData(TipoApresentacao.ResenhaEntreAmigos)]
    [InlineData(TipoApresentacao.Louvor)]
    [InlineData(TipoApresentacao.Karaoke)]
    public void NuncaAbreEventoQueTemConvite(TipoApresentacao tipo)
    {
        var repo = new RepositorioTocaEssa();
        var token = CriarArtista(repo, "Advair");
        var evento = repo.CriarApresentacao(token, "Particular", Hoje, "Casa", tipo);
        repo.AlterarStatusApresentacao(token, evento.Id, StatusApresentacao.EmAndamento);

        var artista = repo.ObterArtistaPeloCodigoFixo(repo.ObterCodigoFixo(token), Hoje)!;

        Assert.Null(artista.CodigoDoShow);
        Assert.Null(artista.DataDoShow);
        Assert.Equal("Advair", artista.NomeArtistico);
    }

    [Fact]
    public void NaoMisturaShowsDeOutroArtista()
    {
        var repo = new RepositorioTocaEssa();
        var advair = CriarArtista(repo, "Advair");
        var bia = CriarArtista(repo, "Bia");
        CriarShow(repo, bia, "Show da Bia", Hoje);

        var artista = repo.ObterArtistaPeloCodigoFixo(repo.ObterCodigoFixo(advair), Hoje)!;

        Assert.Null(artista.CodigoDoShow);
    }

    [Fact]
    public void CodigoDesconhecidoNaoEncontraNinguem()
    {
        var repo = new RepositorioTocaEssa();
        var token = CriarArtista(repo, "Advair");
        _ = repo.ObterCodigoFixo(token);

        Assert.Null(repo.ObterArtistaPeloCodigoFixo("ZZZZZZ", Hoje));
    }

    [Fact]
    public void CodigoFixoIgnoraMaiusculaEEspaco()
    {
        var repo = new RepositorioTocaEssa();
        var token = CriarArtista(repo, "Advair");
        var codigo = repo.ObterCodigoFixo(token);

        Assert.NotNull(repo.ObterArtistaPeloCodigoFixo($" {codigo.ToLowerInvariant()} ", Hoje));
    }

    [Fact]
    public void PedidoEmShowAgendadoContinuaAceito()
    {
        var repo = new RepositorioTocaEssa();
        var token = CriarArtista(repo, "Advair");
        var show = CriarShow(repo, token, "Sábado", Hoje.AddDays(4));

        var pedido = repo.CriarPedido(show.Codigo, "Evidências", null, "Carla", null);

        Assert.Equal(show.Id, pedido.ApresentacaoId);
    }

    private static Apresentacao CriarShow(
        RepositorioTocaEssa repo, string token, string nome, DateOnly data) =>
        repo.CriarApresentacao(token, nome, data, "Bar do Zé");

    private static string CriarArtista(RepositorioTocaEssa repo, string nome)
    {
        var token = repo.CriarContaArtista(nome, $"{nome}-{Guid.NewGuid():N}@artista.com", "senha123").Token;
        repo.SalvarPerfilDaConta(token, new SalvarPerfilArtistico(nome, null));
        return token;
    }
}
