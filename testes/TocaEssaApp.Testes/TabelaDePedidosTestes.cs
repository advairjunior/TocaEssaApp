using TocaEssaApp.Api.Dominio;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Testes;

/// Pedidos guardados também por show: buscar os de um show não percorre
/// os pedidos de todos os outros.
public class TabelaDePedidosTestes
{
    private static readonly Guid ShowA = Guid.NewGuid();
    private static readonly Guid ShowB = Guid.NewGuid();

    private static PedidoMusical Pedido(Guid show, string musica = "Evidências") =>
        new(Guid.NewGuid(), show, musica, null, "Bia", StatusPedidoMusical.Aguardando,
            1, DateTimeOffset.UnixEpoch);

    [Fact]
    public void GuardarSeparaPorShow()
    {
        var tabela = new TabelaDePedidos();
        var a = Pedido(ShowA);
        var b = Pedido(ShowB);

        tabela[a.Id] = a;
        tabela[b.Id] = b;

        Assert.Equal([a], tabela.DoShow(ShowA));
        Assert.Equal([b], tabela.DoShow(ShowB));
        Assert.Empty(tabela.DoShow(Guid.NewGuid()));
        Assert.Equal(2, tabela.Count);
    }

    [Fact]
    public void TrocarOPedidoAtualizaNoShow()
    {
        var tabela = new TabelaDePedidos();
        var pedido = Pedido(ShowA);
        tabela[pedido.Id] = pedido;

        var tocando = pedido with { Status = StatusPedidoMusical.TocandoAgora };
        tabela[pedido.Id] = tocando;

        Assert.Equal([tocando], tabela.DoShow(ShowA));
        Assert.Equal(tocando, tabela[pedido.Id]);
    }

    [Fact]
    public void PedidoQueMudaDeShowSaiDoAntigo()
    {
        var tabela = new TabelaDePedidos();
        var pedido = Pedido(ShowA);
        tabela[pedido.Id] = pedido;

        tabela[pedido.Id] = pedido with { ApresentacaoId = ShowB };

        Assert.Empty(tabela.DoShow(ShowA));
        Assert.Single(tabela.DoShow(ShowB));
    }

    [Fact]
    public void RemoverTiraDosDois()
    {
        var tabela = new TabelaDePedidos();
        var pedido = Pedido(ShowA);
        tabela[pedido.Id] = pedido;

        Assert.True(tabela.TryRemove(pedido.Id, out var removido));

        Assert.Equal(pedido, removido);
        Assert.Empty(tabela.DoShow(ShowA));
        Assert.False(tabela.TryGetValue(pedido.Id, out _));
        Assert.Null(tabela.GetValueOrDefault(pedido.Id));
    }
}
