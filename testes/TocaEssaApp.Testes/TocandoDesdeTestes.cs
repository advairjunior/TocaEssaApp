using TocaEssaApp.Api.Dominio;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Testes;

/// A música que passa a Tocando agora guarda a hora em que começou: o app
/// mostra quanto da música já foi, para o artista e para o público.
public sealed class TocandoDesdeTestes : IDisposable
{
    private static readonly DateTimeOffset Inicio = new(2026, 12, 5, 22, 0, 0, TimeSpan.Zero);
    private readonly string _arquivo =
        Path.Combine(Path.GetTempPath(), $"tocaessa-tocando-{Guid.NewGuid():N}.db");
    private readonly RepositorioTocaEssa _repo;
    private readonly string _token;
    private readonly Apresentacao _show;
    private DateTimeOffset _agora = Inicio;

    public TocandoDesdeTestes()
    {
        _repo = new RepositorioTocaEssa(_arquivo) { Agora = () => _agora };
        _token = _repo.CriarContaArtista("Ana", "ana@tocando.com", "senha").Token;
        _repo.SalvarPerfilDaConta(_token, new SalvarPerfilArtistico("Ana", null));
        _show = _repo.CriarApresentacao(_token, "Bar do Zé", new DateOnly(2026, 12, 5), "Bar");
    }

    [Fact]
    public void PassarATocarGuardaAHoraEAFilaPublicaMostra()
    {
        var pedido = _repo.CriarPedido(_show.Codigo, "Evidências", null, "Bia");
        Assert.Null(pedido.TocandoDesde);

        _agora = Inicio.AddMinutes(7);
        _repo.AlterarStatus(_token, _show.Id, pedido.Id, StatusPedidoMusical.TocandoAgora);

        var publico = Assert.Single(_repo.ListarFilaPublica(_show.Codigo));
        Assert.Equal(Inicio.AddMinutes(7), publico.TocandoDesde);
        var reiniciado = new RepositorioTocaEssa(_arquivo);
        Assert.Equal(Inicio.AddMinutes(7),
            Assert.Single(reiniciado.ListarFilaPublica(_show.Codigo)).TocandoDesde);
    }

    [Fact]
    public void PedidoEmGrupoTambemGuardaAHora()
    {
        var bia = _repo.CriarPedido(_show.Codigo, "Evidências", null, "Bia");
        _repo.CriarPedido(_show.Codigo, "Evidências", null, "Caio");

        _agora = Inicio.AddMinutes(3);
        var grupo = _repo.AlterarStatusDoGrupo(_token, _show.Id, bia.Id,
            StatusPedidoMusical.TocandoAgora);

        Assert.Equal(Inicio.AddMinutes(3), grupo.TocandoDesde);
    }

    public void Dispose()
    {
        Microsoft.Data.Sqlite.SqliteConnection.ClearAllPools();
        foreach (var sufixo in new[] { "", "-shm", "-wal" })
            if (File.Exists(_arquivo + sufixo)) File.Delete(_arquivo + sufixo);
    }
}
