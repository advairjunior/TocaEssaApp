using Microsoft.AspNetCore.StaticFiles;

namespace TocaEssaApp.Api.Infraestrutura;

/// O app pesa uns 3 MB na primeira abertura. A compilação deixa ao lado dos
/// arquivos grandes uma cópia já comprimida no máximo (".br"); quem aceita
/// brotli recebe essa cópia, com o tipo do original. Sem a cópia, ou sem
/// brotli, sai o original de sempre.
public static class ArquivosJaComprimidos
{
    private const string Extensao = ".br";

    /// Vai antes dos arquivos estáticos: troca o caminho pela cópia ".br".
    public static IApplicationBuilder UsarArquivosJaComprimidos(
        this IApplicationBuilder app, IWebHostEnvironment ambiente) =>
        app.Use(async (contexto, proximo) =>
        {
            var caminho = contexto.Request.Path.Value;
            if (caminho is not null &&
                ambiente.WebRootFileProvider.GetFileInfo(caminho + Extensao).Exists)
            {
                // Quem guarda respostas no caminho precisa separar as duas versões.
                contexto.Response.Headers.Vary = "Accept-Encoding";
                if (AceitaBrotli(contexto.Request))
                {
                    contexto.Request.Path = caminho + Extensao;
                }
            }
            await proximo();
        });

    /// Marca a cópia comprimida para o navegador abrir: chamado ao preparar a
    /// resposta dos arquivos estáticos.
    public static void MarcarCompressao(HttpContext contexto)
    {
        if (contexto.Request.Path.Value?.EndsWith(Extensao, StringComparison.Ordinal) == true)
        {
            contexto.Response.Headers.ContentEncoding = "br";
        }
    }

    private static bool AceitaBrotli(HttpRequest pedido) =>
        pedido.GetTypedHeaders().AcceptEncoding.Any(codificacao =>
            codificacao.Value.Equals("br", StringComparison.OrdinalIgnoreCase) &&
            (codificacao.Quality ?? 1) > 0);

    /// O tipo da cópia ".br" é o do original: "main.dart.js.br" é JavaScript.
    public sealed class TipoDoOriginal : IContentTypeProvider
    {
        private readonly FileExtensionContentTypeProvider _tipos = new();

        public bool TryGetContentType(string caminho, out string tipo) =>
            _tipos.TryGetContentType(
                caminho.EndsWith(Extensao, StringComparison.Ordinal) ? caminho[..^Extensao.Length] : caminho,
                out tipo!);
    }
}
