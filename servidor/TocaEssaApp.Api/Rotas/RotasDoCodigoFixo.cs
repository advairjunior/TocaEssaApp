using TocaEssaApp.Api.Infraestrutura;
using static TocaEssaApp.Api.Rotas.AuxiliaresDasRotas;

namespace TocaEssaApp.Api.Rotas;

/// QR fixo do artista. As públicas são novas (autorizadas em 2026-11-03);
/// a privada devolve só o código da conta do token.
public static class RotasDoCodigoFixo
{
    private static readonly TimeZoneInfo FusoDoBrasil =
        TimeZoneInfo.FindSystemTimeZoneById("America/Sao_Paulo");

    public static void MapearRotasDoCodigoFixo(this WebApplication app)
    {
        // Endereço curto do QR; o app usa "#/".
        app.MapGet("/a/{codigo}", (string codigo) =>
            Results.Redirect($"/#/a/{Uri.EscapeDataString(codigo)}"));

        app.MapGet("/api/publico/artistas/{codigo}", (string codigo, RepositorioTocaEssa repositorio) =>
            repositorio.ObterArtistaPeloCodigoFixo(codigo, HojeNoBrasil()) is { } artista
                ? Results.Ok(artista)
                : Results.NotFound());

        app.MapGet("/api/artista/codigo-fixo", (HttpRequest http, RepositorioTocaEssa repositorio) =>
            Results.Ok(new { codigo = repositorio.ObterCodigoFixo(ObterToken(http) ?? string.Empty) }));
    }

    private static DateOnly HojeNoBrasil() =>
        DateOnly.FromDateTime(TimeZoneInfo.ConvertTime(DateTimeOffset.UtcNow, FusoDoBrasil).DateTime);
}
