using TocaEssaApp.Api.Dominio;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Testes;

/// Músicas do acervo que o artista não toca há mais de 90 dias.
public class MusicasEsquecidasTestes
{
    private static readonly DateTimeOffset Hoje = new(2026, 12, 3, 15, 0, 0, TimeSpan.Zero);

    [Fact]
    public void TocadaHaMaisDeNoventaDiasEstaEsquecidaEAsRecentesNao()
    {
        var cenario = CriarCenario();
        var antiga = cenario.Musica("Evidências");
        var recente = cenario.Musica("Asa Branca");
        cenario.TocarNoShow(new DateOnly(2026, 8, 1), antiga);
        cenario.TocarNoShow(new DateOnly(2026, 11, 20), recente);

        var esquecidas = cenario.Repo.ListarMusicasEsquecidas(cenario.Token);

        var unica = Assert.Single(esquecidas);
        Assert.Equal(antiga.Id, unica.MusicaId);
        Assert.Equal(new DateOnly(2026, 8, 1), unica.UltimaVez);
    }

    [Fact]
    public void PedidoTocadoTambemContaComoTocada()
    {
        var cenario = CriarCenario();
        var musica = cenario.Musica("Evidências");
        cenario.TocarNoShow(new DateOnly(2026, 7, 1), musica);
        var show = cenario.Show(new DateOnly(2026, 11, 28));
        var pedido = cenario.Repo.CriarPedido(show.Codigo, "evidencias", null, "Bia");
        cenario.Repo.AlterarStatus(cenario.Token, show.Id, pedido.Id, StatusPedidoMusical.Finalizado);

        Assert.Empty(cenario.Repo.ListarMusicasEsquecidas(cenario.Token));
    }

    [Fact]
    public void NuncaTocadaSoApareceDepoisDeMesesUsandoOApp()
    {
        var cenario = CriarCenario();
        var nunca = cenario.Musica("Macarena");
        cenario.TocarNoShow(new DateOnly(2026, 11, 1), cenario.Musica("Asa Branca"));
        Assert.Empty(cenario.Repo.ListarMusicasEsquecidas(cenario.Token));

        cenario.TocarNoShow(new DateOnly(2026, 6, 1), cenario.Musica("Trem Bala"));
        var esquecidas = cenario.Repo.ListarMusicasEsquecidas(cenario.Token);

        // Nunca tocada vem primeiro; depois, a mais antiga.
        Assert.Equal([nunca.Id, esquecidas[1].MusicaId], esquecidas.Select(m => m.MusicaId));
        Assert.Null(esquecidas[0].UltimaVez);
        Assert.Equal("Trem Bala", esquecidas[1].Titulo);
    }

    [Fact]
    public void NaoMostraMusicaDeOutroArtista()
    {
        var cenario = CriarCenario();
        cenario.TocarNoShow(new DateOnly(2026, 5, 1), cenario.Musica("Evidências"));
        var outro = cenario.Repo.CriarContaArtista("Bia", "bia@artista.com", "senha").Token;

        Assert.Empty(cenario.Repo.ListarMusicasEsquecidas(outro));
    }

    private static Cenario CriarCenario()
    {
        var repo = new RepositorioTocaEssa { Agora = () => Hoje };
        var token = repo.CriarContaArtista("Ana", "ana@artista.com", "senha").Token;
        repo.SalvarPerfilDaConta(token, new SalvarPerfilArtistico("Ana", null));
        var repertorio = repo.CriarRepertorio(token, "Sertanejo");
        return new Cenario(repo, token, repertorio.Id);
    }

    private sealed class Cenario(RepositorioTocaEssa repo, string token, Guid repertorioId)
    {
        public RepositorioTocaEssa Repo { get; } = repo;
        public string Token { get; } = token;

        public MusicaDoRepertorio Musica(string titulo) =>
            Repo.AdicionarMusicaAoRepertorio(Token, repertorioId, titulo, null);

        public Apresentacao Show(DateOnly data) =>
            Repo.CriarApresentacao(Token, $"Show {data}", data, "Bar");

        public void TocarNoShow(DateOnly data, MusicaDoRepertorio musica)
        {
            var show = Show(data);
            var item = Repo.AdicionarMusicasAoSetlist(Token, show.Id, [musica.Id]).Single();
            Repo.MarcarItemDoSetlist(Token, show.Id, item.Id, tocada: true);
        }
    }
}
