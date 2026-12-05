using System.Net.Http.Headers;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Microsoft.Extensions.Logging;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Testes;

/// O app pesa uns 3 MB na primeira abertura. A compilação deixa ao lado de
/// cada arquivo grande uma cópia já comprimida no máximo (".br"), e o
/// servidor entrega essa cópia a quem aceita brotli: menos espera no 4G fraco.
public class ArquivosJaComprimidosTestes
{
    private static readonly byte[] Original = "conteudo original"u8.ToArray();
    private static readonly byte[] Comprimido = [0x1b, 0x02, 0x00, 0x42];

    [Theory]
    [InlineData("/main.dart.js", "text/javascript")]
    [InlineData("/canvaskit/canvaskit.wasm", "application/wasm")]
    public async Task QuemAceitaBrotliRecebeACopiaComprimida(string caminho, string tipo)
    {
        var resposta = await Obter(caminho, aceitaBrotli: true);

        resposta.EnsureSuccessStatusCode();
        Assert.Equal(["br"], resposta.Content.Headers.ContentEncoding);
        Assert.Equal(tipo, resposta.Content.Headers.ContentType?.MediaType);
        Assert.Contains("Accept-Encoding", resposta.Headers.Vary);
        Assert.Equal(Comprimido, await resposta.Content.ReadAsByteArrayAsync());
    }

    [Fact]
    public async Task QuemNaoAceitaBrotliRecebeOOriginal()
    {
        var resposta = await Obter("/main.dart.js", aceitaBrotli: false);

        resposta.EnsureSuccessStatusCode();
        Assert.Empty(resposta.Content.Headers.ContentEncoding);
        Assert.Equal(Original, await resposta.Content.ReadAsByteArrayAsync());
    }

    [Fact]
    public async Task ArquivoSemCopiaComprimidaSaiComoSempre()
    {
        var resposta = await Obter("/flutter_bootstrap.js", aceitaBrotli: true);

        resposta.EnsureSuccessStatusCode();
        Assert.Empty(resposta.Content.Headers.ContentEncoding);
        Assert.Equal(Original, await resposta.Content.ReadAsByteArrayAsync());
    }

    [Fact]
    public async Task ACopiaComprimidaSegueARegraDeCacheDoOriginal()
    {
        var resposta = await Obter("/main.dart.js", aceitaBrotli: true);

        Assert.Equal("no-cache", resposta.Headers.CacheControl?.ToString());
    }

    private static async Task<HttpResponseMessage> Obter(string caminho, bool aceitaBrotli)
    {
        var pasta = Path.Combine(Path.GetTempPath(), $"tocaessa-br-{Guid.NewGuid()}");
        var banco = Path.Combine(pasta, "tocaessa.db");
        var raizWeb = Path.Combine(pasta, "wwwroot");
        void Gravar(string arquivo, byte[] conteudo)
        {
            var completo = Path.Combine(raizWeb, arquivo);
            Directory.CreateDirectory(Path.GetDirectoryName(completo)!);
            File.WriteAllBytes(completo, conteudo);
        }
        Gravar("index.html", Original);
        Gravar("flutter_bootstrap.js", Original);
        Gravar("main.dart.js", Original);
        Gravar("main.dart.js.br", Comprimido);
        Gravar("canvaskit/canvaskit.wasm", Original);
        Gravar("canvaskit/canvaskit.wasm.br", Comprimido);

        await using var fabrica = new WebApplicationFactory<Program>()
            .WithWebHostBuilder(builder =>
            {
                builder.UseSetting(WebHostDefaults.WebRootKey, raizWeb);
                builder.ConfigureLogging(logging => logging.ClearProviders());
                builder.ConfigureAppConfiguration((_, configuracao) =>
                    configuracao.AddInMemoryCollection(
                        new Dictionary<string, string?>
                        {
                            ["ConnectionStrings:DefaultConnection"] = banco,
                            ["Aplicacao:ArquivoBanco"] = banco,
                            ["Aplicacao:ArquivoDados"] = $"{banco}.json"
                        }));
                builder.ConfigureServices(servicos =>
                {
                    servicos.RemoveAll<RepositorioTocaEssa>();
                    servicos.AddSingleton(new RepositorioTocaEssa(banco, $"{banco}.json"));
                });
            });
        using var cliente = fabrica.CreateClient();
        using var pedido = new HttpRequestMessage(HttpMethod.Get, caminho);
        if (aceitaBrotli)
        {
            pedido.Headers.AcceptEncoding.Add(new StringWithQualityHeaderValue("gzip"));
            pedido.Headers.AcceptEncoding.Add(new StringWithQualityHeaderValue("br"));
        }
        var resposta = await cliente.SendAsync(pedido);
        await resposta.Content.LoadIntoBufferAsync();
        return resposta;
    }
}
