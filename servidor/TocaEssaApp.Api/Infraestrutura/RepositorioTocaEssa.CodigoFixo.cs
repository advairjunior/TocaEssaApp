using System.Collections.Concurrent;
using TocaEssaApp.Api.Dominio;

namespace TocaEssaApp.Api.Infraestrutura;

// QR fixo do artista: um código que nunca muda (vai na plaquinha, no adesivo
// e na bio) e abre o show de hoje ou o próximo. Só shows do tipo Pública:
// resenha, louvor e karaokê têm o próprio convite.
public sealed partial class RepositorioTocaEssa
{
    private readonly ConcurrentDictionary<Guid, CodigoFixoDoArtistaRegistro> _codigosFixos = new();

    /// Devolve o código da conta do token, criando na primeira vez.
    public string ObterCodigoFixo(string token)
    {
        var conta = ExigirRegistroArtista(token);
        lock (_sincronizacao)
        {
            if (_codigosFixos.TryGetValue(conta.Id, out var existente)) return existente.Codigo;
            var registro = new CodigoFixoDoArtistaRegistro
            {
                ArtistaId = conta.Id,
                Codigo = CodigoFixoNovo(),
                CriadoEm = DateTimeOffset.UtcNow
            };
            _codigosFixos[conta.Id] = registro;
            SalvarEstado();
            return registro.Codigo;
        }
    }

    /// O que o público vê ao abrir o QR fixo; nulo se o código não existe.
    public ArtistaPeloCodigoFixo? ObterArtistaPeloCodigoFixo(string codigo, DateOnly hoje)
    {
        var procurado = codigo.Trim().ToUpperInvariant();
        var registro = _codigosFixos.Values.FirstOrDefault(item => item.Codigo == procurado);
        var perfil = registro is null ? null : _configuracoesPerfis.GetValueOrDefault(registro.ArtistaId)?.Perfil;
        if (registro is null || perfil is null) return null;
        var show = ShowDoCodigoFixo(registro.ArtistaId, hoje);
        return new ArtistaPeloCodigoFixo(
            perfil.NomeArtistico, perfil.FotoUrl, perfil.Instagram, perfil.Whatsapp,
            show?.Codigo, show?.Data);
    }

    /// O show em andamento; senão, o agendado mais próximo de hoje em diante.
    private Apresentacao? ShowDoCodigoFixo(Guid artistaId, DateOnly hoje)
    {
        var shows = _apresentacoes.Values
            .Where(item => item.ArtistaId == artistaId && item.Tipo == TipoApresentacao.Publica)
            .ToArray();
        return shows.FirstOrDefault(item => item.Status == StatusApresentacao.EmAndamento)
               ?? shows
                   .Where(item => item.Status == StatusApresentacao.Agendada && item.Data >= hoje)
                   .OrderBy(item => item.Data)
                   .ThenBy(item => item.Nome, StringComparer.Ordinal)
                   .FirstOrDefault();
    }

    private string CodigoFixoNovo()
    {
        string codigo;
        do
        {
            codigo = string.Create(6, Random.Shared, static (destino, aleatorio) =>
            {
                for (var i = 0; i < destino.Length; i++)
                    destino[i] = CaracteresCodigo[aleatorio.Next(CaracteresCodigo.Length)];
            });
        } while (_codigosFixos.Values.Any(item => item.Codigo == codigo));
        return codigo;
    }
}
