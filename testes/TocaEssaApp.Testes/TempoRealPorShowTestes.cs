using TocaEssaApp.Api.Dominio;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Testes;

/// Cada gravação avisa só os shows que mudaram: um pedido no show da Ana não
/// faz os celulares do show da Bia buscarem tudo de novo.
public sealed class TempoRealPorShowTestes : IDisposable
{
    private static readonly TimeSpan Espera = TimeSpan.FromMilliseconds(400);
    private readonly string _arquivo =
        Path.Combine(Path.GetTempPath(), $"tocaessa-tempo-real-{Guid.NewGuid()}.db");
    private readonly NotificadorTempoReal _notificador = new();
    private readonly RepositorioTocaEssa _repo;
    private readonly string _tokenDaAna;
    private readonly string _tokenDaBia;
    private readonly Apresentacao _showDaAna;
    private readonly Apresentacao _showDaBia;

    public TempoRealPorShowTestes()
    {
        _repo = new RepositorioTocaEssa(_arquivo, notificador: _notificador);
        _tokenDaAna = CriarArtista("Ana", "ana@tempo-real.com");
        _tokenDaBia = CriarArtista("Bia", "bia@tempo-real.com");
        _showDaAna = _repo.CriarApresentacao(_tokenDaAna, "Show da Ana",
            new DateOnly(2026, 12, 5), "Bar");
        _showDaBia = _repo.CriarApresentacao(_tokenDaBia, "Show da Bia",
            new DateOnly(2026, 12, 5), "Bar");
    }

    [Fact]
    public async Task PedidoNoShowDaAnaNaoAvisaOShowDaBia()
    {
        await using var bia = await Assinar(_showDaBia.Codigo);

        _repo.CriarPedido(_showDaAna.Codigo, "Evidências", null, "Carla");

        Assert.False(await bia.RecebeuAlgo());
    }

    [Fact]
    public async Task PedidoAvisaOProprioShow()
    {
        await using var ana = await Assinar(_showDaAna.Codigo);

        _repo.CriarPedido(_showDaAna.Codigo, "Evidências", null, "Carla");

        Assert.True(await ana.RecebeuAlgo());
    }

    [Fact]
    public async Task CifraDaAnaAvisaSoOsShowsDela()
    {
        await using var ana = await Assinar(_showDaAna.Codigo);
        await using var bia = await Assinar(_showDaBia.Codigo);

        _repo.SalvarCifraDoArtista(_tokenDaAna, "Evidências", null,
            "https://www.cifraclub.com.br/evidencias/");

        Assert.True(await ana.RecebeuAlgo());
        Assert.False(await bia.RecebeuAlgo());
    }

    [Fact]
    public async Task EntrarNaContaNaoAvisaNenhumShow()
    {
        await using var ana = await Assinar(_showDaAna.Codigo);

        _repo.CriarContaArtista("Caio", "caio@tempo-real.com", "senha123");

        Assert.False(await ana.RecebeuAlgo());
    }

    private string CriarArtista(string nome, string email)
    {
        var token = _repo.CriarContaArtista(nome, email, "senha123").Token;
        _repo.SalvarPerfilDaConta(token, new SalvarPerfilArtistico(nome, null));
        return token;
    }

    private async Task<Assinatura> Assinar(string codigo)
    {
        var assinatura = new Assinatura(_notificador, codigo);
        Assert.True(await assinatura.RecebeuAlgo()); // "conectado"
        return assinatura;
    }

    public void Dispose()
    {
        foreach (var arquivo in new[] { _arquivo, $"{_arquivo}-shm", $"{_arquivo}-wal" })
            if (File.Exists(arquivo)) File.Delete(arquivo);
    }

    private sealed class Assinatura : IAsyncDisposable
    {
        private readonly CancellationTokenSource _cancelamento = new();
        private readonly IAsyncEnumerator<string> _eventos;
        private Task<bool>? _proximo;

        public Assinatura(NotificadorTempoReal notificador, string codigo) =>
            _eventos = notificador.Assinar(codigo, _cancelamento.Token)
                .GetAsyncEnumerator(_cancelamento.Token);

        /// Pulsos vêm só a cada 15 s: qualquer evento na espera é aviso.
        public async Task<bool> RecebeuAlgo()
        {
            _proximo ??= _eventos.MoveNextAsync().AsTask();
            var chegou = await Task.WhenAny(_proximo, Task.Delay(Espera)) == _proximo;
            if (chegou) _proximo = null;
            return chegou;
        }

        public async ValueTask DisposeAsync()
        {
            _cancelamento.Cancel();
            try
            {
                if (_proximo is not null) await _proximo;
                await _eventos.DisposeAsync();
            }
            catch (OperationCanceledException) { }
        }
    }
}
