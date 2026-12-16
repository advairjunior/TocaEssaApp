using System.Globalization;
using TocaEssaApp.Api.Dominio;

namespace TocaEssaApp.Api.Infraestrutura;

public sealed partial class RepositorioTocaEssa
{
    private static readonly StringComparer OrdemDosTitulos =
        StringComparer.Create(CultureInfo.GetCultureInfo("pt-BR"), ignoreCase: true);

    /// Acervo do artista do show, para o público achar a música enquanto
    /// digita o pedido: sem repetir a mesma música de dois repertórios, em
    /// ordem de título. Louvor e karaokê não têm pedido de música do acervo.
    public IReadOnlyCollection<SugestaoDePedido> ListarSugestoesDoPedido(string codigo)
    {
        var apresentacao = ObterApresentacaoPublica(codigo)
            ?? throw new ApresentacaoNaoEncontradaException();
        if (apresentacao.Tipo is not (TipoApresentacao.Publica or TipoApresentacao.ResenhaEntreAmigos))
            return [];
        return _musicasDoRepertorio.Values
            .Where(musica => musica.ArtistaId == apresentacao.ArtistaId)
            .OrderBy(musica => musica.Ordem)
            .DistinctBy(musica => (NormalizarMusica(musica.Titulo), NormalizarMusica(musica.Artista)))
            .OrderBy(musica => musica.Titulo, OrdemDosTitulos)
            .Select(musica => new SugestaoDePedido(musica.Titulo, musica.Artista))
            .ToArray();
    }
}
