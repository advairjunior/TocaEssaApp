using TocaEssaApp.Api.Infraestrutura;
using static TocaEssaApp.Api.Rotas.AuxiliaresDasRotas;

namespace TocaEssaApp.Api.Rotas;

/// Avisos no celular (Web Push). Públicas novas, autorizadas em 2026-12-03:
/// a chave do servidor e "me avisar quando tocar" no pedido. As do artista
/// pegam a conta do token.
public static class RotasDosAvisos
{
    public static void MapearRotasDosAvisos(this WebApplication app)
    {
        app.MapGet("/api/publico/avisos/chave", (RepositorioTocaEssa repositorio) =>
            Results.Ok(new { chave = repositorio.ObterChavePublicaDosAvisos() }));

        app.MapPut("/api/artista/avisos", (
            InscricaoNoCelular inscricao, HttpRequest http, RepositorioTocaEssa repositorio) =>
        {
            repositorio.InscreverArtistaNosAvisos(ObterToken(http) ?? string.Empty, inscricao);
            return Results.NoContent();
        });

        app.MapDelete("/api/artista/avisos", (
            string endereco, HttpRequest http, RepositorioTocaEssa repositorio) =>
        {
            repositorio.CancelarAvisosDoArtista(ObterToken(http) ?? string.Empty, endereco);
            return Results.NoContent();
        });

        app.MapPost("/api/publico/pedidos/{pedidoId:guid}/avisos", (
            Guid pedidoId, InscricaoNoCelular inscricao, RepositorioTocaEssa repositorio) =>
        {
            repositorio.InscreverPedidoNosAvisos(pedidoId, inscricao);
            return Results.NoContent();
        });
    }
}
