using TocaEssaApp.Api.Dominio;

namespace TocaEssaApp.Api.Infraestrutura;

/// Música do acervo que não sai faz tempo; [UltimaVez] nula: nunca tocada
/// no app.
public sealed record MusicaEsquecida(
    Guid MusicaId, string Titulo, string? Artista, DateOnly? UltimaVez);

public sealed partial class RepositorioTocaEssa
{
    private const int DiasParaEsquecer = 90;

    /// Acervo sem tocar há mais de 90 dias (setlist marcada ou pedido
    /// tocado), nunca tocadas primeiro e depois as mais antigas. A nunca
    /// tocada só entra quando o artista já usa o app há esse tempo.
    public IReadOnlyList<MusicaEsquecida> ListarMusicasEsquecidas(string token)
    {
        var conta = ExigirRegistroArtista(token);
        var limite = DateOnly.FromDateTime(Agora().UtcDateTime).AddDays(-DiasParaEsquecer);
        lock (_sincronizacao)
        {
            var tocadas = UltimaVezDeCadaMusica(conta.Id);
            var usaHaMeses = tocadas.Count > 0 && tocadas.Values.Min() <= limite;
            return _musicasDoRepertorio.Values
                .Where(musica => musica.ArtistaId == conta.Id)
                .OrderBy(musica => musica.Ordem)
                .DistinctBy(musica => NormalizarMusica(musica.Titulo))
                .Select(musica => new MusicaEsquecida(musica.Id, musica.Titulo, musica.Artista,
                    tocadas.TryGetValue(NormalizarMusica(musica.Titulo), out var data) ? data : null))
                .Where(musica => musica.UltimaVez is { } ultima ? ultima <= limite : usaHaMeses)
                .OrderBy(musica => musica.UltimaVez ?? DateOnly.MinValue)
                .ToArray();
        }
    }

    /// Título normalizado → data do último show em que tocou.
    private Dictionary<string, DateOnly> UltimaVezDeCadaMusica(Guid artistaId)
    {
        var shows = _apresentacoes.Values
            .Where(show => show.ArtistaId == artistaId)
            .ToDictionary(show => show.Id, show => show.Data);
        var tocadas = _itensDoSetlist.Values
            .Where(item => item.Tocada)
            .Select(item => (item.ApresentacaoId, item.Titulo))
            .Concat(_pedidos.Values
                .Where(pedido => StatusComecados.Contains(pedido.Status))
                .Select(pedido => (pedido.ApresentacaoId, Titulo: pedido.Musica)));
        var ultimas = new Dictionary<string, DateOnly>();
        foreach (var (showId, titulo) in tocadas)
        {
            if (!shows.TryGetValue(showId, out var data)) continue;
            var chave = NormalizarMusica(titulo);
            if (!ultimas.TryGetValue(chave, out var atual) || data > atual) ultimas[chave] = data;
        }
        return ultimas;
    }
}
