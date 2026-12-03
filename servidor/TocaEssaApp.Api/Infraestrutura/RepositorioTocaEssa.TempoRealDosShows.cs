namespace TocaEssaApp.Api.Infraestrutura;

// Quem precisa saber de cada gravação: só os shows ligados ao que mudou.
// Antes, toda gravação avisava todos os shows, e os celulares de um show
// buscavam tudo de novo a cada pedido feito em outro.
public sealed partial class RepositorioTocaEssa
{
    /// A que cada registro gravado está ligado. Registro sem ligação
    /// (sessões de login) não avisa ninguém; tipo novo esquecido aqui avisa
    /// todos, como antes, até ganhar a sua linha.
    private readonly record struct LigacaoDoRegistro(
        string? Codigo = null,
        Guid? ApresentacaoId = null,
        Guid? PedidoId = null,
        Guid? ArtistaId = null,
        Guid? PublicoId = null,
        bool Nenhuma = false);

    private static readonly Dictionary<Type, Func<object, LigacaoDoRegistro>>
        LigacoesDosRegistros = new()
        {
            [typeof(ApresentacaoRegistro)] = registro =>
                new(Codigo: ((ApresentacaoRegistro)registro).Codigo),
            [typeof(PedidoMusicalRegistro)] = registro =>
                new(ApresentacaoId: ((PedidoMusicalRegistro)registro).ApresentacaoId),
            [typeof(AvaliacaoPedidoRegistro)] = registro =>
                new(PedidoId: ((AvaliacaoPedidoRegistro)registro).PedidoId),
            [typeof(ParticipacaoResenhaRegistro)] = registro =>
                new(ApresentacaoId: ((ParticipacaoResenhaRegistro)registro).ApresentacaoId),
            [typeof(AcessoAoEventoRegistro)] = registro =>
                new(ApresentacaoId: ((AcessoAoEventoRegistro)registro).ApresentacaoId),
            [typeof(ItemDoSetlistRegistro)] = registro =>
                new(ApresentacaoId: ((ItemDoSetlistRegistro)registro).ApresentacaoId),
            [typeof(EnvioDoPublicoRegistro)] = registro =>
                new(ApresentacaoId: ((EnvioDoPublicoRegistro)registro).ApresentacaoId),
            [typeof(MusicoDaApresentacaoRegistro)] = registro =>
                new(ApresentacaoId: ((MusicoDaApresentacaoRegistro)registro).ApresentacaoId),
            [typeof(ConviteDaApresentacaoRegistro)] = registro =>
                new(ApresentacaoId: ((ConviteDaApresentacaoRegistro)registro).ApresentacaoId),
            [typeof(PerfilArtisticoRegistro)] = registro =>
                new(ArtistaId: ((PerfilArtisticoRegistro)registro).ArtistaId),
            [typeof(ContaArtistaRegistro)] = registro =>
                new(ArtistaId: ((ContaArtistaRegistro)registro).Id),
            [typeof(CifraDoArtistaRegistro)] = registro =>
                new(ArtistaId: ((CifraDoArtistaRegistro)registro).ArtistaId),
            [typeof(CifraEmTextoRegistro)] = registro =>
                new(ArtistaId: ((CifraEmTextoRegistro)registro).ArtistaId),
            [typeof(RepertorioRegistro)] = registro =>
                new(ArtistaId: ((RepertorioRegistro)registro).ArtistaId),
            [typeof(MusicaDoRepertorioRegistro)] = registro =>
                new(ArtistaId: ((MusicaDoRepertorioRegistro)registro).ArtistaId),
            [typeof(TvDaContaRegistro)] = registro =>
                new(ArtistaId: ((TvDaContaRegistro)registro).ArtistaId),
            [typeof(CodigoFixoDoArtistaRegistro)] = registro =>
                new(ArtistaId: ((CodigoFixoDoArtistaRegistro)registro).ArtistaId),
            [typeof(PerfilPublicoRegistro)] = registro =>
                new(PublicoId: ((PerfilPublicoRegistro)registro).Id),
            [typeof(SessaoPublicoRegistro)] = _ => new(Nenhuma: true),
            [typeof(SessaoArtistaRegistro)] = _ => new(Nenhuma: true),
            [typeof(InscricaoNosAvisosRegistro)] = _ => new(Nenhuma: true),
            [typeof(ChaveDoServidorRegistro)] = _ => new(Nenhuma: true),
        };

    internal IReadOnlyCollection<string> CodigosAfetados(IEnumerable<object> mudados)
    {
        var ligacoes = mudados.Select(LigacaoDe).ToArray();
        if (ligacoes.Any(ligacao => ligacao is null))
            return _apresentacoes.Keys.ToArray();

        var conhecidas = ligacoes.Select(ligacao => ligacao!.Value).ToArray();
        var apresentacoes = conhecidas.Select(ApresentacaoDa).OfType<Guid>().ToHashSet();
        var artistas = conhecidas.Select(ligacao => ligacao.ArtistaId).OfType<Guid>().ToHashSet();
        var publicos = conhecidas.Select(ligacao => ligacao.PublicoId).OfType<Guid>().ToHashSet();
        apresentacoes.UnionWith(ShowsDosArtistas(artistas));
        apresentacoes.UnionWith(ShowsDoPublico(publicos));

        return _apresentacoes
            .Where(item => apresentacoes.Contains(item.Value.Id))
            .Select(item => item.Key)
            .Concat(conhecidas.Select(ligacao => ligacao.Codigo).OfType<string>())
            .Distinct(StringComparer.OrdinalIgnoreCase)
            .ToArray();
    }

    private static LigacaoDoRegistro? LigacaoDe(object registro) =>
        LigacoesDosRegistros.TryGetValue(registro.GetType(), out var ligar)
            ? ligar(registro)
            : null;

    private Guid? ApresentacaoDa(LigacaoDoRegistro ligacao) =>
        ligacao.PedidoId is Guid pedidoId && _pedidos.TryGetValue(pedidoId, out var pedido)
            ? pedido.ApresentacaoId
            : ligacao.ApresentacaoId;

    /// Os shows do artista e os em que ele toca como convidado.
    private IEnumerable<Guid> ShowsDosArtistas(HashSet<Guid> artistas)
    {
        if (artistas.Count == 0) return [];
        return _apresentacoes.Values
            .Where(apresentacao => artistas.Contains(apresentacao.ArtistaId))
            .Select(apresentacao => apresentacao.Id)
            .Concat(_musicosDaApresentacao.Keys
                .Where(chave => artistas.Contains(chave.ArtistaId))
                .Select(chave => chave.ApresentacaoId));
    }

    /// A foto e o nome de quem tem conta aparecem nos eventos em que entrou
    /// e nos pedidos que fez.
    private IEnumerable<Guid> ShowsDoPublico(HashSet<Guid> publicos)
    {
        if (publicos.Count == 0) return [];
        return _participacoesResenha.Keys
            .Where(chave => publicos.Contains(chave.PublicoId))
            .Select(chave => chave.ApresentacaoId)
            .Concat(_pedidos.Values
                .Where(pedido => pedido.PublicoId is Guid id && publicos.Contains(id))
                .Select(pedido => pedido.ApresentacaoId));
    }
}
