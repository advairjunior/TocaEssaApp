using TocaEssaApp.Api.Dominio;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Testes;

/// Aviso no celular: pedido novo avisa o artista inscrito; o pedido que
/// passa a Tocando agora avisa quem pediu e pediu para ser avisado.
public sealed class AvisosNoCelularTestes : IDisposable
{
    private const string CelularDaAna = "https://fcm.googleapis.com/fcm/send/ana";
    private const string CelularDaBia = "https://web.push.apple.com/QGJpYQ";
    private const string CelularDaCarla = "https://updates.push.services.mozilla.com/wpush/v2/carla";
    private readonly string _arquivo =
        Path.Combine(Path.GetTempPath(), $"tocaessa-avisos-{Guid.NewGuid()}.db");
    private readonly FilaDeAvisos _fila = new();
    private readonly RepositorioTocaEssa _repo;
    private readonly string _tokenDaAna;
    private readonly string _tokenDaBia;
    private readonly Apresentacao _showDaAna;

    public AvisosNoCelularTestes()
    {
        _repo = new RepositorioTocaEssa(_arquivo, avisos: _fila);
        _tokenDaAna = CriarArtista("Ana", "ana@avisos.com");
        _tokenDaBia = CriarArtista("Bia", "bia@avisos.com");
        _showDaAna = _repo.CriarApresentacao(_tokenDaAna, "Bar do Zé",
            new DateOnly(2026, 12, 5), "Bar");
        _repo.CriarApresentacao(_tokenDaBia, "Show da Bia", new DateOnly(2026, 12, 5), "Bar");
    }

    [Fact]
    public void ChaveDosAvisosEhCriadaUmaVezEFicaGuardada()
    {
        var chave = _repo.ObterChavePublicaDosAvisos();

        Assert.Equal(65, Base64Url.Ler(chave).Length);
        Assert.Equal(chave, _repo.ObterChavePublicaDosAvisos());
        Assert.Equal(chave, new RepositorioTocaEssa(_arquivo).ObterChavePublicaDosAvisos());
    }

    [Fact]
    public void PedidoNovoAvisaSoOArtistaDoShow()
    {
        _repo.InscreverArtistaNosAvisos(_tokenDaAna, Inscricao(CelularDaAna));
        _repo.InscreverArtistaNosAvisos(_tokenDaBia, Inscricao(CelularDaBia));

        _repo.CriarPedido(_showDaAna.Codigo, "Evidências", null, "Carla");

        var aviso = Assert.Single(Avisos());
        Assert.Equal(CelularDaAna, aviso.Endereco);
        Assert.Contains("Pedido novo", aviso.Json);
        Assert.Contains("Evidências", aviso.Json);
        Assert.Contains("Carla", aviso.Json);
    }

    [Fact]
    public void OMesmoCelularInscritoDuasVezesRecebeUmAvisoSo()
    {
        _repo.InscreverArtistaNosAvisos(_tokenDaAna, Inscricao(CelularDaAna));
        _repo.InscreverArtistaNosAvisos(_tokenDaAna, Inscricao(CelularDaAna));

        _repo.CriarPedido(_showDaAna.Codigo, "Evidências", null, "Carla");

        Assert.Single(Avisos());
    }

    [Fact]
    public void CelularCanceladoOuRecusadoPeloServicoNaoRecebeMais()
    {
        _repo.InscreverArtistaNosAvisos(_tokenDaAna, Inscricao(CelularDaAna));
        _repo.InscreverArtistaNosAvisos(_tokenDaAna, Inscricao(CelularDaBia));
        _repo.CancelarAvisosDoArtista(_tokenDaAna, CelularDaAna);
        _repo.RemoverInscricaoDosAvisos(CelularDaBia);

        _repo.CriarPedido(_showDaAna.Codigo, "Evidências", null, "Carla");

        Assert.Empty(Avisos());
    }

    [Fact]
    public void InscricaoSobreviveAoReinicio()
    {
        _repo.InscreverArtistaNosAvisos(_tokenDaAna, Inscricao(CelularDaAna));
        var fila = new FilaDeAvisos();
        var reiniciado = new RepositorioTocaEssa(_arquivo, avisos: fila);

        reiniciado.CriarPedido(_showDaAna.Codigo, "Evidências", null, "Carla");

        Assert.True(fila.TentarLer(out var aviso));
        Assert.Equal(CelularDaAna, aviso!.Endereco);
    }

    [Fact]
    public void TocandoAgoraAvisaQuemPediuUmaVezSo()
    {
        var pedido = _repo.CriarPedido(_showDaAna.Codigo, "Evidências", null, "Carla");
        _repo.InscreverPedidoNosAvisos(pedido.Id, Inscricao(CelularDaCarla));

        _repo.AlterarStatus(_tokenDaAna, _showDaAna.Id, pedido.Id, StatusPedidoMusical.Aceito);
        Assert.Empty(Avisos());
        _repo.AlterarStatus(_tokenDaAna, _showDaAna.Id, pedido.Id, StatusPedidoMusical.TocandoAgora);

        var aviso = Assert.Single(Avisos());
        Assert.Equal(CelularDaCarla, aviso.Endereco);
        Assert.Contains("Tocando agora", aviso.Json);
        Assert.Contains("Evidências", aviso.Json);

        _repo.AlterarStatus(_tokenDaAna, _showDaAna.Id, pedido.Id, StatusPedidoMusical.Aceito);
        _repo.AlterarStatus(_tokenDaAna, _showDaAna.Id, pedido.Id, StatusPedidoMusical.TocandoAgora);
        Assert.Empty(Avisos());
    }

    [Fact]
    public void PedidoQueNaoExisteNaoRecebeInscricao()
    {
        Assert.Throws<PedidoMusicalNaoEncontradoException>(() =>
            _repo.InscreverPedidoNosAvisos(Guid.NewGuid(), Inscricao(CelularDaCarla)));
    }

    [Theory]
    [InlineData("https://meu-servidor.com/push")]
    [InlineData("http://fcm.googleapis.com/fcm/send/x")]
    [InlineData("https://fcm.googleapis.com.golpe.com/x")]
    [InlineData("nao-e-endereco")]
    public void SoAceitaServicosDePushConhecidos(string endereco)
    {
        // O servidor manda o aviso para o endereço: um qualquer viraria
        // porta para chamar outros sites em nome dele.
        Assert.Throws<InscricaoNosAvisosInvalidaException>(() =>
            _repo.InscreverArtistaNosAvisos(_tokenDaAna, Inscricao(endereco)));
    }

    [Fact]
    public void ChavesDoCelularPrecisamSerValidas()
    {
        Assert.Throws<InscricaoNosAvisosInvalidaException>(() =>
            _repo.InscreverArtistaNosAvisos(_tokenDaAna,
                new InscricaoNoCelular(CelularDaAna, "curta", "x")));
    }

    private static InscricaoNoCelular Inscricao(string endereco) => new(endereco,
        "BCVxsr7N_eNgVRqvHtD0zTZsEc6-VV-JvLexhqUzORcxaOzi6-AYWXvTBHm4bjyPjs7Vd8pZGH6SRpkNtoIAiw4",
        "BTBZMqHH6r4Tts7J_aSIgg");

    private List<AvisoNoCelular> Avisos()
    {
        var avisos = new List<AvisoNoCelular>();
        while (_fila.TentarLer(out var aviso)) avisos.Add(aviso!);
        return avisos;
    }

    private string CriarArtista(string nome, string email)
    {
        var token = _repo.CriarContaArtista(nome, email, "senha123").Token;
        _repo.SalvarPerfilDaConta(token, new SalvarPerfilArtistico(nome, null));
        return token;
    }

    public void Dispose()
    {
        foreach (var arquivo in new[] { _arquivo, $"{_arquivo}-shm", $"{_arquivo}-wal" })
            if (File.Exists(arquivo)) File.Delete(arquivo);
    }
}
