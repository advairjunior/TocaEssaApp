using TocaEssaApp.Api.Dominio;
using TocaEssaApp.Api.Infraestrutura;
using Microsoft.Extensions.FileProviders;
using System.Text.Json.Serialization;
using TocaEssaApp.Api.Rotas;
using static TocaEssaApp.Api.Rotas.AuxiliaresDasRotas;

var builder = WebApplication.CreateBuilder(args);

var arquivoBanco = builder.Configuration["Aplicacao:ArquivoBanco"]
    ?? Path.Combine("dados", "tocaessa.db");
var arquivoJsonLegado = builder.Configuration["Aplicacao:ArquivoDados"]
    ?? Path.Combine("dados", "tocaessa.json");
var conexaoPostgres = builder.Configuration.GetConnectionString("DefaultConnection");
if (!Path.IsPathRooted(arquivoBanco))
    arquivoBanco = Path.Combine(builder.Environment.ContentRootPath, arquivoBanco);
if (!Path.IsPathRooted(arquivoJsonLegado))
    arquivoJsonLegado = Path.Combine(builder.Environment.ContentRootPath, arquivoJsonLegado);
var pastaFotos = Path.Combine(Path.GetDirectoryName(arquivoBanco)!, "fotos");
Directory.CreateDirectory(pastaFotos);
var notificadorTempoReal = new NotificadorTempoReal();
builder.Services.AddSingleton(notificadorTempoReal);
var filaDeAvisos = new FilaDeAvisos();
builder.Services.AddSingleton(filaDeAvisos);
// Criado só quando pedido: quem troca o repositório (os testes) não abre
// este banco.
builder.Services.AddSingleton(_ => new RepositorioTocaEssa(
    conexaoPostgres ?? arquivoBanco, arquivoJsonLegado, notificadorTempoReal, filaDeAvisos));
// Avisos no celular saem em segundo plano, fora do caminho do pedido.
builder.Services.AddHostedService(servicos => new EnviadorDeAvisos(
    filaDeAvisos,
    servicos.GetRequiredService<RepositorioTocaEssa>(),
    new HttpClient { Timeout = TimeSpan.FromSeconds(15) },
    servicos.GetRequiredService<ILogger<EnviadorDeAvisos>>()));
// Show esquecido aberto encerra sozinho, 3 h depois do fim previsto.
builder.Services.AddHostedService(servicos => new EncerradorDeShowsEsquecidos(
    servicos.GetRequiredService<RepositorioTocaEssa>(),
    TimeSpan.FromMinutes(15),
    servicos.GetRequiredService<ILogger<EncerradorDeShowsEsquecidos>>()));
// Relógio do show avisa no celular: faltam 30 min, 10 min e fim do contrato.
builder.Services.AddHostedService(servicos => new AvisadorDoRelogio(
    servicos.GetRequiredService<RepositorioTocaEssa>(),
    TimeSpan.FromMinutes(1),
    servicos.GetRequiredService<ILogger<AvisadorDoRelogio>>()));
builder.Services.AddSingleton(new ArmazenamentoDeImagens(
    builder.Configuration, conexaoPostgres ?? arquivoBanco));
builder.Services.AddSingleton(new ArmazenamentoDeStories(
    builder.Configuration, Path.Combine(Path.GetDirectoryName(arquivoBanco)!, "stories"),
    exigeR2: builder.Environment.IsProduction()));
// Chave da API do YouTube só no ambiente (YouTube__ChaveDaApi no Render).
builder.Services.AddSingleton<ILeitorDePlaylist>(new LeitorDePlaylistDoYouTube(
    new HttpClient { Timeout = TimeSpan.FromSeconds(20) },
    builder.Configuration["YouTube:ChaveDaApi"]));
builder.Services.ConfigureHttpJsonOptions(opcoes =>
    opcoes.SerializerOptions.Converters.Add(new JsonStringEnumConverter()));
builder.Services.AddCors(opcoes => opcoes.AddDefaultPolicy(politica => politica
    .AllowAnyOrigin()
    .AllowAnyHeader()
    .AllowAnyMethod()));

var app = builder.Build();

app.UseMiddleware<TocaEssaApp.Api.TratamentoDeErros>();
app.UseCors();
app.UseDefaultFiles();
app.UsarArquivosJaComprimidos(app.Environment);
app.UseStaticFiles(CacheDosArquivosDoApp.Opcoes());
app.Use(async (contexto, proximo) =>
{
    if (contexto.Request.Path.StartsWithSegments("/api/perfil-artistico") ||
        contexto.Request.Path.StartsWithSegments("/api/apresentacoes") ||
        contexto.Request.Path.StartsWithSegments("/api/artista/cifras") ||
        contexto.Request.Path.StartsWithSegments("/api/artista/repertorios"))
    {
        var repositorio = contexto.RequestServices.GetRequiredService<RepositorioTocaEssa>();
        repositorio.ValidarSessaoArtista(ObterToken(contexto.Request) ?? string.Empty);
    }
    await proximo();
});
app.UseStaticFiles(new StaticFileOptions
{
    FileProvider = new PhysicalFileProvider(pastaFotos),
    RequestPath = "/arquivos"
});

app.MapearRotasDoArtista();
app.MapearRotasDeCifrasERepertorios();
app.MapearRotasDaSetlistEDoLouvor();
app.MapearRotasDoPublico();
app.MapearRotasDasApresentacoes();
app.MapearRotasDosStories();
app.MapearRotasDoKaraoke();
app.MapearRotasDaTv();
app.MapearRotasDosMusicosDaNoite();
app.MapearRotasDoCodigoFixo();
app.MapearRotasDosAvisos();

app.MapFallbackToFile("index.html", CacheDosArquivosDoApp.Opcoes());

app.Run();

public partial class Program;
