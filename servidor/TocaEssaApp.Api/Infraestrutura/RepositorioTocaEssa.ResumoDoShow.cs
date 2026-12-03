using System.Globalization;
using System.Text.Json;
using TocaEssaApp.Api.Dominio;

namespace TocaEssaApp.Api.Infraestrutura;

public sealed partial class RepositorioTocaEssa
{
    private static readonly CultureInfo PortuguesDoBrasil = CultureInfo.GetCultureInfo("pt-BR");

    private static bool FoiEncerrado(ApresentacaoRegistro show, string? antes) =>
        show.Status == StatusApresentacao.Encerrada &&
        antes is not null &&
        JsonSerializer.Deserialize<ApresentacaoRegistro>(antes)?.Status != StatusApresentacao.Encerrada;

    /// Resumo da noite no celular do dono e dos músicos, na hora em que o show
    /// encerra: o servidor grátis dorme de madrugada e não avisaria de manhã.
    private void AvisarResumoDoShow(Guid apresentacaoId)
    {
        var show = _apresentacoes.Values.FirstOrDefault(item => item.Id == apresentacaoId);
        if (show is null) return;
        var dados = MontarRetrospectiva(apresentacaoId);
        if (dados.MusicasTocadas == 0 && dados.PedidosConsiderados == 0) return;
        Enfileirar(InscricoesDosArtistasDaNoite(show), new
        {
            titulo = $"Fim de show · {show.Nome}",
            texto = TextoDoResumo(dados),
            abrir = "./#/artista",
            marca = $"resumo-{show.Codigo}",
        });
    }

    /// "12 músicas tocadas · 8 pedidos · nota 4,8", só com o que houve.
    private static string TextoDoResumo(DadosDaRetrospectiva dados) => string.Join(" · ",
        new[]
        {
            dados.MusicasTocadas switch
            {
                0 => null,
                1 => "1 música tocada",
                var n => $"{n} músicas tocadas",
            },
            dados.PedidosConsiderados switch
            {
                0 => null,
                1 => "1 pedido",
                var n => $"{n} pedidos",
            },
            dados.MediaDasAvaliacoes is { } media
                ? $"nota {media.ToString("0.0", PortuguesDoBrasil)}"
                : null,
        }.Where(parte => parte is not null));
}
