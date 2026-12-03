using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Data.Sqlite;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Microsoft.Extensions.Logging;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Testes;

/// O Program só abre o banco quando alguém pede o repositório. Teste que
/// troca o repositório não toca no banco configurado: antes, vários testes
/// em paralelo criavam as tabelas do mesmo arquivo ao mesmo tempo
/// ("table already exists" na máquina limpa do GitHub).
public class RepositorioSobDemandaTestes
{
    [Fact]
    public async Task RepositorioTrocadoNaoAbreOBancoConfigurado()
    {
        var configurado = Path.Combine(Path.GetTempPath(), $"tocaessa-nao-abrir-{Guid.NewGuid():N}.db");
        var proprio = Path.Combine(Path.GetTempPath(), $"tocaessa-proprio-{Guid.NewGuid():N}.db");
        try
        {
            await using var fabrica = new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
            {
                builder.ConfigureLogging(logging => logging.ClearProviders());
                // UseSetting chega antes de o Program ler o caminho do banco.
                builder.UseSetting("Aplicacao:ArquivoBanco", configurado);
                builder.UseSetting("Aplicacao:ArquivoDados", $"{configurado}.json");
                builder.ConfigureServices(servicos =>
                {
                    servicos.RemoveAll<RepositorioTocaEssa>();
                    servicos.AddSingleton(new RepositorioTocaEssa(proprio, $"{proprio}.json"));
                });
            });

            using var cliente = fabrica.CreateClient();
            (await cliente.GetAsync("/api/saude")).EnsureSuccessStatusCode();

            Assert.False(File.Exists(configurado));
            Assert.True(File.Exists(proprio));
        }
        finally
        {
            SqliteConnection.ClearAllPools();
            foreach (var arquivo in new[] { configurado, proprio })
                foreach (var sufixo in new[] { "", "-shm", "-wal", ".json" })
                    if (File.Exists(arquivo + sufixo)) File.Delete(arquivo + sufixo);
        }
    }
}
