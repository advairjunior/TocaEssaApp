using TocaEssaApp.Api.Dominio;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Api;

public sealed class TratamentoDeErros(RequestDelegate proximo)
{
    public async Task InvokeAsync(HttpContext contexto)
    {
        try
        {
            await proximo(contexto);
        }
        catch (PerfilArtisticoNaoCadastradoException excecao)
        {
            contexto.Response.StatusCode = StatusCodes.Status409Conflict;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = excecao.Message });
        }
        catch (ApresentacaoNaoEncontradaException)
        {
            contexto.Response.StatusCode = StatusCodes.Status404NotFound;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "Apresentação não encontrada." });
        }
        catch (PedidoMusicalNaoEncontradoException)
        {
            contexto.Response.StatusCode = StatusCodes.Status404NotFound;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "Pedido Musical não encontrado." });
        }
        catch (InscricaoNosAvisosInvalidaException)
        {
            contexto.Response.StatusCode = StatusCodes.Status400BadRequest;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "Este celular não aceita avisos." });
        }
        catch (PedidoMusicalNaoPodeSerCanceladoException)
        {
            contexto.Response.StatusCode = StatusCodes.Status409Conflict;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "Este Pedido Musical já foi analisado e não pode mais ser cancelado."
            });
        }
        catch (FilaMusicalInvalidaException)
        {
            contexto.Response.StatusCode = StatusCodes.Status409Conflict;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "A Fila Musical mudou. Atualize e tente novamente." });
        }
        catch (PedidosEncerradosException)
        {
            contexto.Response.StatusCode = StatusCodes.Status409Conflict;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "Os pedidos desta Apresentação estão encerrados." });
        }
        catch (EmailPublicoJaCadastradoException)
        {
            contexto.Response.StatusCode = StatusCodes.Status409Conflict;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "Este e-mail já possui uma conta." });
        }
        catch (CredenciaisPublicasInvalidasException)
        {
            contexto.Response.StatusCode = StatusCodes.Status401Unauthorized;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "E-mail ou senha inválidos." });
        }
        catch (SessaoPublicaInvalidaException)
        {
            contexto.Response.StatusCode = StatusCodes.Status401Unauthorized;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "Entre novamente para continuar." });
        }
        catch (IdentificacaoPublicaObrigatoriaException)
        {
            contexto.Response.StatusCode = StatusCodes.Status401Unauthorized;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "Entre com seu Perfil do Público para participar desta resenha."
            });
        }
        catch (AvaliacaoInvalidaException)
        {
            contexto.Response.StatusCode = StatusCodes.Status400BadRequest;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "Escolha de 1 a 5 estrelas." });
        }
        catch (CifraJaExisteNaMusicaException)
        {
            contexto.Response.StatusCode = StatusCodes.Status409Conflict;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "Essa música já tem cifra colada." });
        }
        catch (MusicaJaNaSetlistException)
        {
            contexto.Response.StatusCode = StatusCodes.Status409Conflict;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "Essa música já está na setlist." });
        }
        catch (ItemDoSetlistJaTocadoException)
        {
            contexto.Response.StatusCode = StatusCodes.Status409Conflict;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "Música já tocada não sai da setlist." });
        }
        catch (OrdemDoSetlistInvalidaException)
        {
            contexto.Response.StatusCode = StatusCodes.Status400BadRequest;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "A setlist mudou em outro aparelho. Atualize e tente de novo."
            });
        }
        catch (NomeDoSolicitanteObrigatorioException)
        {
            contexto.Response.StatusCode = StatusCodes.Status400BadRequest;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "Informe seu nome." });
        }
        catch (ShowNaoIniciadoException)
        {
            contexto.Response.StatusCode = StatusCodes.Status409Conflict;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "Inicie a apresentação antes de marcar o intervalo."
            });
        }
        catch (PedidoAindaNaoTocadoException)
        {
            contexto.Response.StatusCode = StatusCodes.Status409Conflict;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "A avaliação fica disponível depois que a música for tocada."
            });
        }
        catch (EmailArtistaJaCadastradoException)
        {
            contexto.Response.StatusCode = StatusCodes.Status409Conflict;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "Este e-mail já possui uma conta de artista."
            });
        }
        catch (CredenciaisArtistaInvalidasException)
        {
            contexto.Response.StatusCode = StatusCodes.Status401Unauthorized;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "E-mail ou senha inválidos." });
        }
        catch (SessaoArtistaInvalidaException)
        {
            contexto.Response.StatusCode = StatusCodes.Status401Unauthorized;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "Entre na conta do artista para continuar."
            });
        }
        catch (UrlDeCifraInvalidaException)
        {
            contexto.Response.StatusCode = StatusCodes.Status400BadRequest;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "Informe um link público HTTP ou HTTPS válido."
            });
        }
        catch (StoriesFechadosException)
        {
            contexto.Response.StatusCode = StatusCodes.Status409Conflict;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "Os stories deste show estão fechados."
            });
        }
        catch (StoriesIndisponiveisException)
        {
            contexto.Response.StatusCode = StatusCodes.Status503ServiceUnavailable;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "Stories indisponíveis no momento."
            });
        }
        catch (EnvioInvalidoException)
        {
            contexto.Response.StatusCode = StatusCodes.Status400BadRequest;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "Envie um vídeo de até 100 MB ou uma foto de até 15 MB."
            });
        }
        catch (LimiteDeEnviosException)
        {
            contexto.Response.StatusCode = StatusCodes.Status429TooManyRequests;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "Este show já recebeu o máximo de vídeos e fotos."
            });
        }
        catch (EnvioNaoEncontradoException)
        {
            contexto.Response.StatusCode = StatusCodes.Status404NotFound;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "Story não encontrado." });
        }
        catch (DadosDeCifraInvalidosException)
        {
            contexto.Response.StatusCode = StatusCodes.Status400BadRequest;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "Informe música e artista com até 200 caracteres."
            });
        }
        catch (CifraDoArtistaNaoEncontradaException)
        {
            contexto.Response.StatusCode = StatusCodes.Status404NotFound;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "Cifra não encontrada."
            });
        }
        catch (RecursoDisponivelSomenteNaResenhaException)
        {
            contexto.Response.StatusCode = StatusCodes.Status409Conflict;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "Este recurso está disponível somente na Resenha entre Amigos."
            });
        }
        catch (ErroDoKaraokeException excecao)
        {
            contexto.Response.StatusCode = excecao.Status;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = excecao.Message });
        }
        catch (ErroDoConviteException excecao)
        {
            contexto.Response.StatusCode = excecao.Status;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = excecao.Message });
        }
        catch (ErroDaTvException excecao)
        {
            contexto.Response.StatusCode = excecao.Status;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = excecao.Message });
        }
        catch (DestinatarioAloObrigatorioException)
        {
            contexto.Response.StatusCode = StatusCodes.Status400BadRequest;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "Informe para quem o artista deve mandar o Alô."
            });
        }
        catch (IdentificacaoAvaliadorObrigatoriaException)
        {
            contexto.Response.StatusCode = StatusCodes.Status400BadRequest;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "Não foi possível identificar esta avaliação. Atualize a página."
            });
        }
        catch (ValorApoioPixInvalidoException)
        {
            contexto.Response.StatusCode = StatusCodes.Status400BadRequest;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "Informe um valor entre R$ 1,00 e R$ 1.000,00."
            });
        }
        catch (ConfiguracaoPixInvalidaException)
        {
            contexto.Response.StatusCode = StatusCodes.Status400BadRequest;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "Revise os dados Pix no perfil do artista."
            });
        }
        catch (ApoioPixIndisponivelException)
        {
            contexto.Response.StatusCode = StatusCodes.Status404NotFound;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "O apoio por Pix não está disponível nesta apresentação."
            });
        }
        catch (RepertorioNaoEncontradoException)
        {
            contexto.Response.StatusCode = StatusCodes.Status404NotFound;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "Repertório não encontrado." });
        }
        catch (MusicaDoRepertorioNaoEncontradaException)
        {
            contexto.Response.StatusCode = StatusCodes.Status404NotFound;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "Música não encontrada no repertório." });
        }
        catch (OrdemDoRepertorioInvalidaException)
        {
            contexto.Response.StatusCode = StatusCodes.Status400BadRequest;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "O repertório mudou. Atualize a página e tente de novo."
            });
        }
        catch (ItemDoSetlistNaoEncontradoException)
        {
            contexto.Response.StatusCode = StatusCodes.Status404NotFound;
            await contexto.Response.WriteAsJsonAsync(new { mensagem = "Item não encontrado no setlist." });
        }
        catch (EscolhaDoLouvorInvalidaException)
        {
            contexto.Response.StatusCode = StatusCodes.Status400BadRequest;
            await contexto.Response.WriteAsJsonAsync(new
            {
                mensagem = "O hino mudou. Atualize a página e tente de novo."
            });
        }
    }
}
