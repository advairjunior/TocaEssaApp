using TocaEssaApp.Api.Dominio;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Testes;

/// Ao encerrar o show (na mão ou sozinho, quando esquecido), o celular do
/// artista recebe o resumo da noite. Na hora: o servidor grátis dorme de
/// madrugada e não acordaria para avisar de manhã.
public sealed class ResumoDoShowTestes : IDisposable
{
    private static readonly DateTimeOffset Inicio = new(2026, 12, 5, 22, 0, 0, TimeSpan.Zero);
    private const string CelularDaAna = "https://fcm.googleapis.com/fcm/send/ana";
    // Com banco: o aviso sai no SalvarEstado, que só grava com arquivo.
    private readonly string _arquivo =
        Path.Combine(Path.GetTempPath(), $"tocaessa-resumo-{Guid.NewGuid():N}.db");
    private readonly FilaDeAvisos _fila = new();
    private readonly RepositorioTocaEssa _repo;
    private readonly string _token;
    private readonly Apresentacao _show;
    private DateTimeOffset _agora = Inicio;

    public ResumoDoShowTestes()
    {
        _repo = new RepositorioTocaEssa(_arquivo, avisos: _fila) { Agora = () => _agora };
        _token = _repo.CriarContaArtista("Ana", "ana@resumo.com", "senha").Token;
        _repo.SalvarPerfilDaConta(_token, new SalvarPerfilArtistico("Ana", null));
        _show = _repo.CriarApresentacao(_token, "Bar do Zé", new DateOnly(2026, 12, 5), "Bar");
        _repo.InscreverArtistaNosAvisos(_token, new InscricaoNoCelular(CelularDaAna,
            "BCVxsr7N_eNgVRqvHtD0zTZsEc6-VV-JvLexhqUzORcxaOzi6-AYWXvTBHm4bjyPjs7Vd8pZGH6SRpkNtoIAiw4",
            "BTBZMqHH6r4Tts7J_aSIgg"));
        _repo.AlterarStatusApresentacao(_token, _show.Id, StatusApresentacao.EmAndamento);
    }

    [Fact]
    public void EncerrarAvisaComMusicasEPedidos()
    {
        var evidencias = _repo.CriarPedido(_show.Codigo, "Evidências", null, "Bia");
        _repo.CriarPedido(_show.Codigo, "Asa Branca", null, "Caio");
        _repo.AlterarStatus(_token, _show.Id, evidencias.Id, StatusPedidoMusical.Finalizado);
        Avisos();

        _repo.AlterarStatusApresentacao(_token, _show.Id, StatusApresentacao.Encerrada);

        var aviso = Assert.Single(Avisos());
        Assert.Equal(CelularDaAna, aviso.Endereco);
        Assert.Contains("Fim de show · Bar do Zé", aviso.Json);
        Assert.Contains("1 música tocada", aviso.Json);
        Assert.Contains("2 pedidos", aviso.Json);
    }

    [Fact]
    public void ShowSemNadaNaoAvisa()
    {
        Avisos();

        _repo.AlterarStatusApresentacao(_token, _show.Id, StatusApresentacao.Encerrada);

        Assert.Empty(Avisos());
    }

    [Fact]
    public void ShowEsquecidoEncerradoSozinhoTambemAvisa()
    {
        _repo.CriarPedido(_show.Codigo, "Evidências", null, "Bia");
        Avisos();

        _agora = Inicio.AddHours(8);
        _repo.EncerrarShowsEsquecidos();

        Assert.Contains("Fim de show", Assert.Single(Avisos()).Json);
    }

    [Fact]
    public void ReabrirEEncerrarDeNovoNaoRepeteOResumoDoMesmoEstado()
    {
        _repo.CriarPedido(_show.Codigo, "Evidências", null, "Bia");
        _repo.AlterarStatusApresentacao(_token, _show.Id, StatusApresentacao.Encerrada);
        Avisos();

        // Salvar outra coisa com o show já encerrado não avisa de novo.
        _repo.CriarApresentacao(_token, "Outro", new DateOnly(2026, 12, 6), "Bar");

        Assert.Empty(Avisos());
    }

    public void Dispose()
    {
        Microsoft.Data.Sqlite.SqliteConnection.ClearAllPools();
        foreach (var sufixo in new[] { "", "-shm", "-wal" })
            if (File.Exists(_arquivo + sufixo)) File.Delete(_arquivo + sufixo);
    }

    private List<AvisoNoCelular> Avisos()
    {
        var avisos = new List<AvisoNoCelular>();
        while (_fila.TentarLer(out var aviso)) avisos.Add(aviso!);
        return avisos;
    }
}
