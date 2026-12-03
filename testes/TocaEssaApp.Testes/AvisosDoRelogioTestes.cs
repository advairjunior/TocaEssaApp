using TocaEssaApp.Api.Dominio;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Testes;

/// O relógio do show avisa no celular com a tela apagada: faltam 30 min,
/// faltam 10 min e acabou o tempo contratado. Cada marco uma vez só.
public sealed class AvisosDoRelogioTestes
{
    private static readonly DateTimeOffset Inicio = new(2026, 12, 5, 22, 0, 0, TimeSpan.Zero);
    private const string CelularDaAna = "https://fcm.googleapis.com/fcm/send/ana";
    private readonly FilaDeAvisos _fila = new();
    private readonly RepositorioTocaEssa _repo;
    private readonly string _token;
    private readonly Apresentacao _show;
    private DateTimeOffset _agora = Inicio;

    public AvisosDoRelogioTestes()
    {
        _repo = new RepositorioTocaEssa(avisos: _fila) { Agora = () => _agora };
        _token = _repo.CriarContaArtista("Ana", "ana@relogio.com", "senha").Token;
        _repo.SalvarPerfilDaConta(_token, new SalvarPerfilArtistico("Ana", null));
        _show = _repo.CriarApresentacao(_token, "Bar do Zé", new DateOnly(2026, 12, 5), "Bar");
        _repo.InscreverArtistaNosAvisos(_token, new InscricaoNoCelular(CelularDaAna,
            "BCVxsr7N_eNgVRqvHtD0zTZsEc6-VV-JvLexhqUzORcxaOzi6-AYWXvTBHm4bjyPjs7Vd8pZGH6SRpkNtoIAiw4",
            "BTBZMqHH6r4Tts7J_aSIgg"));
        _repo.ConfigurarRelogio(_token, _show.Id, 120, intervaloPausaRelogio: true);
        _repo.AlterarStatusApresentacao(_token, _show.Id, StatusApresentacao.EmAndamento);
        Avisos(); // descarta o que veio antes
    }

    [Fact]
    public void FaltandoTrintaMinutosAvisaUmaVez()
    {
        _agora = Inicio.AddMinutes(89);
        _repo.AvisarMarcosDoRelogio();
        Assert.Empty(Avisos());

        _agora = Inicio.AddMinutes(91);
        _repo.AvisarMarcosDoRelogio();
        var aviso = Assert.Single(Avisos());
        Assert.Equal(CelularDaAna, aviso.Endereco);
        Assert.Contains("Faltam 30 min", aviso.Json);
        Assert.Contains("Bar do Zé", aviso.Json);

        _agora = Inicio.AddMinutes(93);
        _repo.AvisarMarcosDoRelogio();
        Assert.Empty(Avisos());
    }

    [Fact]
    public void DezMinutosEFimDoTempoTambemAvisam()
    {
        _agora = Inicio.AddMinutes(111);
        _repo.AvisarMarcosDoRelogio();
        Assert.Contains("Faltam 10 min", Assert.Single(Avisos()).Json);

        _agora = Inicio.AddMinutes(121);
        _repo.AvisarMarcosDoRelogio();
        Assert.Contains("Acabou o tempo", Assert.Single(Avisos()).Json);
    }

    [Fact]
    public void IntervaloQuePausaORelogioAdiaOAviso()
    {
        _agora = Inicio.AddMinutes(60);
        _repo.IniciarIntervalo(_token, _show.Id);
        _agora = Inicio.AddMinutes(80);
        _repo.EncerrarIntervalo(_token, _show.Id);

        _agora = Inicio.AddMinutes(95);
        _repo.AvisarMarcosDoRelogio();
        Assert.Empty(Avisos());

        _agora = Inicio.AddMinutes(111);
        _repo.AvisarMarcosDoRelogio();
        Assert.Contains("Faltam 30 min", Assert.Single(Avisos()).Json);
    }

    [Fact]
    public void MarcoQueJaPassouHaTempoNaoAvisaAtrasado()
    {
        // Servidor acordou com 20 min faltando: o "30 min" já não vale.
        _agora = Inicio.AddMinutes(100);
        _repo.AvisarMarcosDoRelogio();

        Assert.Empty(Avisos());
    }

    [Fact]
    public void ShowSemContratoOuEncerradoNaoAvisa()
    {
        _repo.ConfigurarRelogio(_token, _show.Id, null, intervaloPausaRelogio: false);
        _agora = Inicio.AddMinutes(91);
        _repo.AvisarMarcosDoRelogio();
        Assert.Empty(Avisos());

        _repo.ConfigurarRelogio(_token, _show.Id, 120, intervaloPausaRelogio: false);
        _repo.AlterarStatusApresentacao(_token, _show.Id, StatusApresentacao.Encerrada);
        Avisos();
        _repo.AvisarMarcosDoRelogio();
        Assert.Empty(Avisos());
    }

    private List<AvisoNoCelular> Avisos()
    {
        var avisos = new List<AvisoNoCelular>();
        while (_fila.TentarLer(out var aviso)) avisos.Add(aviso!);
        return avisos;
    }
}
