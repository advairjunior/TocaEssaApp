using System.Collections.Concurrent;
using System.Security.Cryptography;
using System.Text.Json;
using TocaEssaApp.Api.Dominio;

namespace TocaEssaApp.Api.Infraestrutura;

public sealed record InscricaoNoCelular(string Endpoint, string P256dh, string Auth);

public sealed class InscricaoNosAvisosInvalidaException : Exception { }

// Aviso no celular (Web Push): quem se inscreve e o que vira aviso. O envio
// é do EnviadorDeAvisos, fora do lock.
public sealed partial class RepositorioTocaEssa
{
    private const string ChavePrivadaDosAvisos = "avisos-vapid-privada";
    private const string ChavePublicaDosAvisos = "avisos-vapid-publica";

    // O servidor manda o aviso para o endereço da inscrição: só os serviços
    // de push dos navegadores, para ninguém usá-lo para chamar outros sites.
    private static readonly string[] ServicosDePush =
    [
        "fcm.googleapis.com", "push.apple.com", "push.services.mozilla.com",
        "notify.windows.com",
    ];

    private readonly ConcurrentDictionary<Guid, InscricaoNosAvisosRegistro> _inscricoesNosAvisos = new();
    private readonly ConcurrentDictionary<string, ChaveDoServidorRegistro> _chavesDoServidor = new();
    private readonly FilaDeAvisos? _avisos;

    private static readonly JsonSerializerOptions JsonDoAviso = new()
    {
        Encoder = System.Text.Encodings.Web.JavaScriptEncoder.Create(
            System.Text.Unicode.UnicodeRanges.All),
    };

    /// A chave é criada na primeira vez e guardada no banco: nada para
    /// configurar no Render.
    public string ObterChavePublicaDosAvisos()
    {
        lock (_sincronizacao)
        {
            if (_chavesDoServidor.TryGetValue(ChavePublicaDosAvisos, out var guardada))
                return guardada.Valor;
            using var chave = ECDsa.Create(ECCurve.NamedCurves.nistP256);
            var publica = Base64Url.Escrever(CriptografiaDoPush.PublicaSemCompressao(chave));
            _chavesDoServidor[ChavePrivadaDosAvisos] = new ChaveDoServidorRegistro
            {
                Nome = ChavePrivadaDosAvisos,
                Valor = Base64Url.Escrever(CriptografiaDoPush.PrivadaDe(chave)),
            };
            _chavesDoServidor[ChavePublicaDosAvisos] = new ChaveDoServidorRegistro
            {
                Nome = ChavePublicaDosAvisos,
                Valor = publica,
            };
            SalvarEstado();
            return publica;
        }
    }

    internal ECDsa ObterChaveDeAssinaturaDosAvisos()
    {
        var publica = ObterChavePublicaDosAvisos();
        return CriptografiaDoPush.ImportarChaveDeAssinatura(
            Base64Url.Ler(_chavesDoServidor[ChavePrivadaDosAvisos].Valor), Base64Url.Ler(publica));
    }

    public void InscreverArtistaNosAvisos(string token, InscricaoNoCelular inscricao)
    {
        lock (_sincronizacao)
        {
            var conta = ObterRegistroArtista(token) ?? throw new SessaoArtistaInvalidaException();
            Inscrever(inscricao, conta.Id, null);
        }
    }

    public void CancelarAvisosDoArtista(string token, string endereco)
    {
        lock (_sincronizacao)
        {
            var conta = ObterRegistroArtista(token) ?? throw new SessaoArtistaInvalidaException();
            RemoverInscricoes(item => item.Endereco == endereco && item.ArtistaId == conta.Id);
        }
    }

    /// Quem pediu é avisado quando o pedido começar a tocar.
    public void InscreverPedidoNosAvisos(Guid pedidoId, InscricaoNoCelular inscricao)
    {
        lock (_sincronizacao)
        {
            if (!_pedidos.TryGetValue(pedidoId, out var pedido) || !StatusAtivos.Contains(pedido.Status))
                throw new PedidoMusicalNaoEncontradoException();
            Inscrever(inscricao, null, pedidoId);
        }
    }

    /// O serviço do celular disse que a inscrição acabou (404 ou 410).
    internal void RemoverInscricaoDosAvisos(string endereco)
    {
        lock (_sincronizacao) RemoverInscricoes(item => item.Endereco == endereco);
    }

    private void Inscrever(InscricaoNoCelular inscricao, Guid? artistaId, Guid? pedidoId)
    {
        Validar(inscricao);
        RemoverInscricoesSemSalvar(item => item.Endereco == inscricao.Endpoint &&
            item.ArtistaId == artistaId && item.PedidoId == pedidoId);
        var registro = new InscricaoNosAvisosRegistro
        {
            Id = Guid.NewGuid(),
            Endereco = inscricao.Endpoint,
            ChavePublica = inscricao.P256dh,
            Autenticacao = inscricao.Auth,
            ArtistaId = artistaId,
            PedidoId = pedidoId,
            CriadaEm = DateTimeOffset.UtcNow,
        };
        _inscricoesNosAvisos[registro.Id] = registro;
        SalvarEstado();
    }

    private static void Validar(InscricaoNoCelular inscricao)
    {
        if (!Uri.TryCreate(inscricao.Endpoint, UriKind.Absolute, out var endereco) ||
            endereco.Scheme != Uri.UriSchemeHttps || !DeServicoDePush(endereco.Host) ||
            !ChaveTemTamanho(inscricao.P256dh, 65) || !ChaveTemTamanho(inscricao.Auth, 16))
            throw new InscricaoNosAvisosInvalidaException();
    }

    private static bool DeServicoDePush(string host) => ServicosDePush.Any(servico =>
        host.Equals(servico, StringComparison.OrdinalIgnoreCase) ||
        host.EndsWith("." + servico, StringComparison.OrdinalIgnoreCase));

    private static bool ChaveTemTamanho(string? texto, int tamanho)
    {
        try { return texto is not null && Base64Url.Ler(texto).Length == tamanho; }
        catch (FormatException) { return false; }
    }

    private void RemoverInscricoes(Func<InscricaoNosAvisosRegistro, bool> condicao)
    {
        if (RemoverInscricoesSemSalvar(condicao)) SalvarEstado();
    }

    private bool RemoverInscricoesSemSalvar(Func<InscricaoNosAvisosRegistro, bool> condicao)
    {
        var removidas = _inscricoesNosAvisos.Values.Where(condicao).Select(item => item.Id).ToArray();
        foreach (var id in removidas) _inscricoesNosAvisos.TryRemove(id, out _);
        return removidas.Length > 0;
    }

    /// Chamado pela gravação com o que mudou: pedido novo avisa o artista
    /// (e os músicos da noite); pedido que passou a Tocando agora avisa quem
    /// pediu, uma vez só.
    private void AvisarMudancasDosPedidos(List<(object Registro, string? Antes)> mudados)
    {
        if (_avisos is null) return;
        foreach (var (registro, antes) in mudados)
        {
            if (registro is ApresentacaoRegistro show && FoiEncerrado(show, antes))
                AvisarResumoDoShow(show.Id);
            if (registro is not PedidoMusicalRegistro gravado ||
                !_pedidos.TryGetValue(gravado.Id, out var pedido)) continue;
            if (antes is null) AvisarPedidoNovo(pedido);
            else if (ComecouATocar(pedido, antes)) AvisarQueEstaTocando(pedido);
        }
    }

    private static bool ComecouATocar(PedidoMusical pedido, string antes) =>
        pedido.Status == StatusPedidoMusical.TocandoAgora &&
        JsonSerializer.Deserialize<PedidoMusicalRegistro>(antes)?.Status != StatusPedidoMusical.TocandoAgora;

    private void AvisarPedidoNovo(PedidoMusical pedido)
    {
        var apresentacao = _apresentacoes.Values.FirstOrDefault(item => item.Id == pedido.ApresentacaoId);
        if (apresentacao is null) return;
        var titulo = pedido.Tipo == TipoPedido.Alo ? "Alô novo" : "Pedido novo";
        var texto = pedido.NomeSolicitante is { Length: > 0 } nome
            ? $"{pedido.Musica} · {nome}"
            : pedido.Musica;
        Enfileirar(InscricoesDosArtistasDaNoite(apresentacao),
            new { titulo = $"{titulo} · {apresentacao.Nome}", texto, abrir = "./#/artista",
                marca = $"pedidos-{apresentacao.Codigo}" });
    }

    /// Celulares do dono do show e dos músicos convidados daquela noite.
    private IEnumerable<InscricaoNosAvisosRegistro> InscricoesDosArtistasDaNoite(
        Apresentacao apresentacao)
    {
        var artistas = _musicosDaApresentacao.Keys
            .Where(chave => chave.ApresentacaoId == apresentacao.Id)
            .Select(chave => chave.ArtistaId)
            .Append(apresentacao.ArtistaId)
            .ToHashSet();
        return _inscricoesNosAvisos.Values.Where(item =>
            item.ArtistaId is Guid id && artistas.Contains(id));
    }

    private void AvisarQueEstaTocando(PedidoMusical pedido)
    {
        var codigo = _apresentacoes.Values.FirstOrDefault(item => item.Id == pedido.ApresentacaoId)?.Codigo;
        var inscritos = _inscricoesNosAvisos.Values.Where(item => item.PedidoId == pedido.Id).ToArray();
        Enfileirar(inscritos, new
        {
            titulo = "Tocando agora",
            texto = $"{pedido.Musica}, o seu pedido",
            abrir = $"./#/publico/{codigo}",
            marca = $"tocando-{pedido.Id}",
        });
        // Uma vez só: a inscrição do pedido acaba aqui.
        foreach (var inscricao in inscritos) _inscricoesNosAvisos.TryRemove(inscricao.Id, out _);
    }

    private void Enfileirar(IEnumerable<InscricaoNosAvisosRegistro> inscricoes, object conteudo)
    {
        var json = JsonSerializer.Serialize(conteudo, JsonDoAviso);
        foreach (var endereco in inscricoes.DistinctBy(item => item.Endereco))
            _avisos!.Enfileirar(new AvisoNoCelular(
                endereco.Endereco, endereco.ChavePublica, endereco.Autenticacao, json));
    }
}
