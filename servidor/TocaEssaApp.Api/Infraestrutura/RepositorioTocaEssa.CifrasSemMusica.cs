using TocaEssaApp.Api.Dominio;

namespace TocaEssaApp.Api.Infraestrutura;

public sealed partial class RepositorioTocaEssa
{
    private const int LinhasDoInicioDaCifra = 3;

    /// Cifras coladas que nenhuma música usa: nem do acervo, nem de uma
    /// setlist, nem um pedido de show que ainda não acabou. Ficam guardadas
    /// até o artista ligá-las a uma música; nada é apagado.
    public IReadOnlyCollection<CifraSemMusica> ListarCifrasSemMusica(string token)
    {
        var conta = ExigirRegistroArtista(token);
        var emUso = CifrasEmUso(conta.Id);
        return _cifrasEmTexto.Values
            .Where(cifra => cifra.ArtistaId == conta.Id && !emUso.Contains(cifra.Id))
            .OrderBy(cifra => cifra.Musica, OrdemDosTitulos)
            .Select(cifra => new CifraSemMusica(
                cifra.Id, cifra.Musica, cifra.Artista, InicioDaCifra(cifra.Conteudo), cifra.AtualizadaEm))
            .ToArray();
    }

    /// Leva a cifra para o nome da música do acervo. Não sobrescreve a
    /// cifra que a música já tenha.
    public void LigarCifraAMusica(string token, Guid cifraId, Guid musicaId)
    {
        lock (_sincronizacao)
        {
            var conta = ExigirRegistroArtista(token);
            var (chaveAntiga, cifra) = _cifrasEmTexto.FirstOrDefault(par =>
                par.Value.Id == cifraId && par.Value.ArtistaId == conta.Id);
            if (cifra is null) throw new CifraDoArtistaNaoEncontradaException();
            if (!_musicasDoRepertorio.TryGetValue(musicaId, out var musica) || musica.ArtistaId != conta.Id)
                throw new MusicaDoRepertorioNaoEncontradaException();
            var nova = CriarChave(conta.Id, musica.Titulo, musica.Artista);
            var daMusica = ProcurarMesmaMusica(_cifrasEmTexto, nova);
            if (daMusica?.Id == cifraId) return;
            if (daMusica is not null) throw new CifraJaExisteNaMusicaException();
            _cifrasEmTexto.TryRemove(chaveAntiga, out _);
            cifra.Musica = musica.Titulo;
            cifra.Artista = musica.Artista;
            cifra.MusicaNormalizada = nova.Musica;
            cifra.ArtistaNormalizado = nova.Artista;
            _cifrasEmTexto[nova] = cifra;
            SalvarEstado();
        }
    }

    private HashSet<Guid> CifrasEmUso(Guid artistaId)
    {
        var showsAbertos = _apresentacoes.Values
            .Where(show => show.ArtistaId == artistaId && show.Status != StatusApresentacao.Encerrada)
            .Select(show => show.Id);
        var nomes = _musicasDoRepertorio.Values
            .Where(musica => musica.ArtistaId == artistaId)
            .Select(musica => (musica.Titulo, musica.Artista))
            .Concat(_itensDoSetlist.Values
                .Where(item => item.ArtistaId == artistaId)
                .Select(item => (item.Titulo, item.Artista)))
            .Concat(showsAbertos.SelectMany(_pedidos.DoShow)
                .Select(pedido => (Titulo: pedido.Musica, pedido.Artista)));
        return nomes
            .Select(nome => ProcurarMesmaMusica(_cifrasEmTexto, CriarChave(artistaId, nome.Titulo, nome.Artista))?.Id)
            .OfType<Guid>()
            .ToHashSet();
    }

    private static string InicioDaCifra(string conteudo) => string.Join('\n', conteudo
        .Split('\n')
        .Where(linha => !string.IsNullOrWhiteSpace(linha))
        .Take(LinhasDoInicioDaCifra));
}
