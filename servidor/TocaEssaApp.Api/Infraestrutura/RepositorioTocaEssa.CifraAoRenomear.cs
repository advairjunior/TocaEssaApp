using System.Collections.Concurrent;

namespace TocaEssaApp.Api.Infraestrutura;

public sealed partial class RepositorioTocaEssa
{
    /// A cifra colada e o link são guardados pelo nome da música: ao
    /// renomear no acervo, vão para o nome novo. Copia em vez de mover se
    /// outra música do acervo ainda usa o nome velho, e não sobrescreve a
    /// cifra que o nome novo já tenha. Chame dentro do lock.
    private void LevarCifrasParaONomeNovo(
        MusicaDoRepertorioRegistro musica, string tituloAntigo, string? artistaAntigo)
    {
        var antiga = CriarChave(musica.ArtistaId, tituloAntigo, artistaAntigo);
        var nova = CriarChave(musica.ArtistaId, musica.Titulo, musica.Artista);
        if (antiga == nova) return;
        var nomeVelhoEmUso = _musicasDoRepertorio.Values.Any(outra =>
            outra.Id != musica.Id &&
            CriarChave(outra.ArtistaId, outra.Titulo, outra.Artista) == antiga);

        LevarRegistro(_cifrasEmTexto, antiga, nova, nomeVelhoEmUso,
            copia => new CifraEmTextoRegistro
            {
                Id = Guid.NewGuid(),
                ArtistaId = copia.ArtistaId,
                Conteudo = copia.Conteudo,
                AtualizadaEm = copia.AtualizadaEm,
            },
            registro =>
            {
                registro.Musica = musica.Titulo;
                registro.Artista = musica.Artista;
                registro.MusicaNormalizada = nova.Musica;
                registro.ArtistaNormalizado = nova.Artista;
            });
        LevarRegistro(_cifrasDoArtista, antiga, nova, nomeVelhoEmUso,
            copia => new CifraDoArtistaRegistro
            {
                Id = Guid.NewGuid(),
                ArtistaId = copia.ArtistaId,
                Url = copia.Url,
                Fonte = copia.Fonte,
                CriadaEm = copia.CriadaEm,
                AtualizadaEm = copia.AtualizadaEm,
            },
            registro =>
            {
                registro.Musica = musica.Titulo;
                registro.Artista = musica.Artista;
                registro.MusicaNormalizada = nova.Musica;
                registro.ArtistaNormalizado = nova.Artista;
            });
    }

    private static void LevarRegistro<T>(
        ConcurrentDictionary<(Guid ArtistaId, string Musica, string Artista), T> registros,
        (Guid ArtistaId, string Musica, string Artista) antiga,
        (Guid ArtistaId, string Musica, string Artista) nova,
        bool copiar, Func<T, T> copia, Action<T> renomear) where T : class
    {
        var registro = ProcurarMesmaMusica(registros, antiga);
        if (registro is null || ProcurarMesmaMusica(registros, nova) is not null) return;
        var levado = copiar ? copia(registro) : registro;
        if (!copiar)
            registros.TryRemove(registros.First(par => ReferenceEquals(par.Value, registro)).Key, out _);
        renomear(levado);
        registros[nova] = levado;
    }
}
