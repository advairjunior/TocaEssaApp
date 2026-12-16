using System.Collections.Concurrent;
using System.Security.Cryptography;
using System.Text.Json;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using TocaEssaApp.Api.Dominio;

namespace TocaEssaApp.Api.Infraestrutura;

public sealed partial class RepositorioTocaEssa
{
    private const string CaracteresCodigo = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private readonly ConcurrentDictionary<string, Apresentacao> _apresentacoes = new();
    private readonly TabelaDePedidos _pedidos = new();
    private readonly ConcurrentDictionary<(Guid PedidoId, string Avaliador),
        AvaliacaoPedidoRegistro> _avaliacoes = new();
    private readonly ConcurrentDictionary<Guid, PerfilPublicoRegistro> _perfisPublicos = new();
    private readonly ConcurrentDictionary<(Guid ApresentacaoId, Guid PublicoId),
        ParticipacaoResenhaRegistro> _participacoesResenha = new();
    private readonly ConcurrentDictionary<(Guid ApresentacaoId, string Visitante),
        AcessoAoEventoRegistro> _acessosAoEvento = new();
    private readonly ConcurrentDictionary<string, SessaoPublicoRegistro> _sessoesPublicas = new();
    private readonly ConcurrentDictionary<Guid, ContaArtistaRegistro> _contasArtistas = new();
    private readonly ConcurrentDictionary<string, SessaoArtistaRegistro> _sessoesArtistas = new();
    private readonly ConcurrentDictionary<(Guid ArtistaId, string Musica, string Artista),
        CifraDoArtistaRegistro> _cifrasDoArtista = new();
    private readonly ConcurrentDictionary<(Guid ArtistaId, string Musica, string Artista),
        CifraEmTextoRegistro> _cifrasEmTexto = new();
    private readonly ConcurrentDictionary<Guid, EnvioDoPublicoRegistro> _enviosDoPublico = new();
    private readonly ConcurrentDictionary<Guid, RepertorioRegistro> _repertorios = new();
    private readonly ConcurrentDictionary<Guid, MusicaDoRepertorioRegistro> _musicasDoRepertorio = new();
    private readonly ConcurrentDictionary<Guid, ItemDoSetlistRegistro> _itensDoSetlist = new();
    private readonly ConcurrentDictionary<Guid, ConfiguracaoPerfilArtistico>
        _configuracoesPerfis = new();
    private readonly object _sincronizacao = new();
    private readonly string? _caminhoBanco;
    private readonly string? _caminhoJsonLegado;
    private readonly bool _usaPostgres;
    private readonly NotificadorTempoReal? _notificador;
    private Dictionary<Type, Dictionary<string, string>>? _registrosGravados;
    private PerfilArtistico? _perfil;
    private ConfiguracaoPerfilArtistico? _configuracaoPerfil;
    private static readonly PasswordHasher<PerfilPublicoRegistro> Senhas = new();
    private static readonly PasswordHasher<ContaArtistaRegistro> SenhasArtista = new();

    public RepositorioTocaEssa(
        string? caminhoBanco = null,
        string? caminhoJsonLegado = null,
        NotificadorTempoReal? notificador = null,
        FilaDeAvisos? avisos = null)
    {
        _avisos = avisos;
        _caminhoBanco = caminhoBanco;
        _usaPostgres = caminhoBanco?.Contains("Host=", StringComparison.OrdinalIgnoreCase) == true
            || caminhoBanco?.StartsWith("postgres", StringComparison.OrdinalIgnoreCase) == true;
        _caminhoJsonLegado = caminhoJsonLegado;
        _notificador = notificador;
        CarregarEstado();
    }

    internal PerfilArtistico? ObterPerfil() => _perfil;

    internal ConfiguracaoPerfilArtistico? ObterConfiguracaoPerfil() =>
        _configuracaoPerfil;
}

public sealed record EstadoPersistido(
    PerfilArtistico? Perfil,
    IReadOnlyCollection<Apresentacao> Apresentacoes,
    IReadOnlyCollection<PedidoMusical> Pedidos);

public sealed class PerfilArtisticoNaoCadastradoException : Exception
{
    public PerfilArtisticoNaoCadastradoException()
        : base("Cadastre o Perfil Artístico antes de criar uma Apresentação.") { }
}

public sealed class ApresentacaoNaoEncontradaException : Exception { }

public sealed class PedidoMusicalNaoEncontradoException : Exception { }

public sealed class PedidoMusicalNaoPodeSerCanceladoException : Exception { }

public sealed class FilaMusicalInvalidaException : Exception { }

public sealed class PedidosEncerradosException : Exception { }

public sealed class EmailPublicoJaCadastradoException : Exception { }

public sealed class CredenciaisPublicasInvalidasException : Exception { }

public sealed class SessaoPublicaInvalidaException : Exception { }

public sealed class IdentificacaoPublicaObrigatoriaException : Exception { }

public sealed class AvaliacaoInvalidaException : Exception { }

public sealed class PedidoAindaNaoTocadoException : Exception { }

public sealed class ShowNaoIniciadoException : Exception { }

public sealed class NomeDoSolicitanteObrigatorioException : Exception { }

public sealed class MusicaJaNaSetlistException : Exception { }

public sealed class ItemDoSetlistJaTocadoException : Exception { }

public sealed class OrdemDoSetlistInvalidaException : Exception { }
public sealed class ApoioPixIndisponivelException : Exception { }

public sealed class EmailArtistaJaCadastradoException : Exception { }

public sealed class CredenciaisArtistaInvalidasException : Exception { }

public sealed class SessaoArtistaInvalidaException : Exception { }

public sealed class UrlDeCifraInvalidaException : Exception { }

public sealed class DadosDeCifraInvalidosException : Exception { }

public sealed class CifraDoArtistaNaoEncontradaException : Exception { }

public sealed class CifraJaExisteNaMusicaException : Exception { }

public sealed class RepertorioNaoEncontradoException : Exception { }

public sealed class MusicaDoRepertorioNaoEncontradaException : Exception { }

public sealed class OrdemDoRepertorioInvalidaException : Exception { }

public sealed class ItemDoSetlistNaoEncontradoException : Exception { }

public sealed class EscolhaDoLouvorInvalidaException : Exception { }

public sealed class RecursoDisponivelSomenteNaResenhaException : Exception { }

public sealed class DestinatarioAloObrigatorioException : Exception { }

public sealed class IdentificacaoAvaliadorObrigatoriaException : Exception { }

public sealed class StoriesFechadosException : Exception { }

public sealed class EnvioInvalidoException : Exception { }

public sealed class LimiteDeEnviosException : Exception { }

public sealed class EnvioNaoEncontradoException : Exception { }
