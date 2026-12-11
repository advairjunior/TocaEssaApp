using TocaEssaApp.Api.Dominio;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Testes;

/// Show que o artista esqueceu aberto: 3 horas sem nada depois do tempo
/// contratado (ou de 4 horas, sem contrato), o servidor encerra sozinho.
public class ShowsEsquecidosTestes
{
    private static readonly DateTimeOffset Inicio = new(2026, 12, 3, 21, 0, 0, TimeSpan.Zero);

    [Fact]
    public void ShowDentroDoPrazoContinuaAberto()
    {
        var cenario = CriarCenario(contratadaMinutos: 180);
        cenario.Agora = Inicio.AddHours(5).AddMinutes(59);

        Assert.Equal(0, cenario.Repo.EncerrarShowsEsquecidos());

        Assert.Equal(StatusApresentacao.EmAndamento, Status(cenario));
    }

    [Fact]
    public void TresHorasDepoisDoContratoEncerraNoFimDoContrato()
    {
        var cenario = CriarCenario(contratadaMinutos: 180);
        cenario.Agora = Inicio.AddHours(6).AddMinutes(1);

        Assert.Equal(1, cenario.Repo.EncerrarShowsEsquecidos());

        var show = cenario.Repo.ListarApresentacoes(cenario.Token).Single();
        Assert.Equal(StatusApresentacao.Encerrada, show.Status);
        Assert.False(show.PedidosAbertos);
        // O fim fica no contrato, não na hora em que o servidor percebeu:
        // assim o ritmo médio e a retrospectiva não contam a madrugada.
        Assert.Equal(Inicio.AddHours(3),
            cenario.Repo.ObterRelogio(cenario.Token, cenario.Show.Id).EncerradaEm);
    }

    [Fact]
    public void PedidoDepoisDoContratoAdiaEMarcaOFim()
    {
        // O pedido leva a hora do relógio do repositório: 4 h depois do início.
        var cenario = CriarCenario(contratadaMinutos: 180);
        cenario.Agora = Inicio.AddHours(4);
        var pedido = cenario.Repo.CriarPedido(cenario.Show.Codigo, "Evidências", null, "Bia");
        Assert.Equal(Inicio.AddHours(4), pedido.CriadoEm);

        cenario.Agora = pedido.CriadoEm.AddHours(2).AddMinutes(30);
        Assert.Equal(0, cenario.Repo.EncerrarShowsEsquecidos());

        cenario.Agora = pedido.CriadoEm.AddHours(3).AddMinutes(1);
        Assert.Equal(1, cenario.Repo.EncerrarShowsEsquecidos());
        Assert.Equal(pedido.CriadoEm,
            cenario.Repo.ObterRelogio(cenario.Token, cenario.Show.Id).EncerradaEm);
    }

    [Fact]
    public void SemContratoEsperaQuatroHorasMaisTres()
    {
        var cenario = CriarCenario(contratadaMinutos: null);
        cenario.Agora = Inicio.AddHours(6).AddMinutes(59);
        Assert.Equal(0, cenario.Repo.EncerrarShowsEsquecidos());

        cenario.Agora = Inicio.AddHours(7).AddMinutes(1);
        Assert.Equal(1, cenario.Repo.EncerrarShowsEsquecidos());
    }

    [Fact]
    public void IntervaloAbertoFechaNoFimSemContarAMadrugada()
    {
        var cenario = CriarCenario(contratadaMinutos: 180);
        cenario.Agora = Inicio.AddHours(2);
        cenario.Repo.IniciarIntervalo(cenario.Token, cenario.Show.Id);

        cenario.Agora = Inicio.AddHours(8);
        cenario.Repo.EncerrarShowsEsquecidos();

        var relogio = cenario.Repo.ObterRelogio(cenario.Token, cenario.Show.Id);
        Assert.Null(relogio.EmIntervaloDesde);
        Assert.Equal(3600, relogio.SegundosEmIntervalo);
    }

    [Fact]
    public void ShowAgendadoOuEncerradoNaoMuda()
    {
        var cenario = CriarCenario(contratadaMinutos: 60);
        cenario.Repo.AlterarStatusApresentacao(
            cenario.Token, cenario.Show.Id, StatusApresentacao.Encerrada);
        var outro = cenario.Repo.CriarApresentacao(
            cenario.Token, "Outro", new DateOnly(2026, 12, 3), "Bar");
        cenario.Agora = Inicio.AddDays(2);

        Assert.Equal(0, cenario.Repo.EncerrarShowsEsquecidos());

        Assert.Equal(StatusApresentacao.Agendada, cenario.Repo
            .ListarApresentacoes(cenario.Token).Single(s => s.Id == outro.Id).Status);
        Assert.Equal(Inicio, cenario.Repo
            .ObterRelogio(cenario.Token, cenario.Show.Id).EncerradaEm);
    }

    [Fact]
    public async Task ServicoConfereAoComecarSemEsperarOIntervalo()
    {
        var cenario = CriarCenario(contratadaMinutos: 60);
        cenario.Agora = Inicio.AddHours(5);
        using var servico = new EncerradorDeShowsEsquecidos(
            cenario.Repo, TimeSpan.FromHours(1),
            Microsoft.Extensions.Logging.Abstractions.NullLogger<EncerradorDeShowsEsquecidos>.Instance);

        await servico.StartAsync(CancellationToken.None);
        for (var i = 0; i < 50 && Status(cenario) != StatusApresentacao.Encerrada; i++)
            await Task.Delay(20);
        await servico.StopAsync(CancellationToken.None);

        Assert.Equal(StatusApresentacao.Encerrada, Status(cenario));
    }

    private static StatusApresentacao Status(Cenario cenario) =>
        cenario.Repo.ListarApresentacoes(cenario.Token).Single().Status;

    private static Cenario CriarCenario(int? contratadaMinutos, DateTimeOffset? inicio = null)
    {
        var repo = new RepositorioTocaEssa();
        var token = repo.CriarContaArtista("Ana", "ana@artista.com", "senha").Token;
        repo.SalvarPerfilDaConta(token, new SalvarPerfilArtistico("Ana", null));
        var show = repo.CriarApresentacao(token, "Bar do Zé", new DateOnly(2026, 12, 3), "Centro");
        var cenario = new Cenario(repo, token, show) { Agora = inicio ?? Inicio };
        repo.Agora = () => cenario.Agora;
        repo.ConfigurarRelogio(token, show.Id, contratadaMinutos, intervaloPausaRelogio: false);
        repo.AlterarStatusApresentacao(token, show.Id, StatusApresentacao.EmAndamento);
        return cenario;
    }

    private sealed class Cenario(RepositorioTocaEssa repo, string token, Apresentacao show)
    {
        public RepositorioTocaEssa Repo { get; } = repo;
        public string Token { get; } = token;
        public Apresentacao Show { get; } = show;
        public DateTimeOffset Agora { get; set; } = Inicio;
    }
}
