using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using TocaEssaApp.Api.Infraestrutura;

namespace TocaEssaApp.Testes;

/// Web Push cifrado como manda a RFC 8291 (aes128gcm), conferido com o
/// exemplo do Apêndice A, e assinatura VAPID (RFC 8292).
public sealed class CriptografiaDoPushTestes
{
    // RFC 8291, Apêndice A.
    private const string Texto = "V2hlbiBJIGdyb3cgdXAsIEkgd2FudCB0byBiZSBhIHdhdGVybWVsb24";
    private const string PublicaDoServidor =
        "BP4z9KsN6nGRTbVYI_c7VJSPQTBtkgcy27mlmlMoZIIgDll6e3vCYLocInmYWAmS6TlzAC8wEqKK6PBru3jl7A8";
    private const string PrivadaDoServidor = "yfWPiYE-n46HLnH0KqZOF1fJJU3MYrct3AELtAQ-oRw";
    private const string PublicaDoCelular =
        "BCVxsr7N_eNgVRqvHtD0zTZsEc6-VV-JvLexhqUzORcxaOzi6-AYWXvTBHm4bjyPjs7Vd8pZGH6SRpkNtoIAiw4";
    private const string Sal = "DGv6ra1nlYgDCS1FRnbzlw";
    private const string Autenticacao = "BTBZMqHH6r4Tts7J_aSIgg";
    private const string Cabecalho =
        "DGv6ra1nlYgDCS1FRnbzlwAAEABBBP4z9KsN6nGRTbVYI_c7VJSPQTBtkgcy27mlmlMoZIIgDll6e3vCYLocInmYWAmS6TlzAC8wEqKK6PBru3jl7A8";
    private const string Cifrado =
        "8pfeW0KbunFT06SuDKoJH9Ql87S1QUrdirN6GcG7sFz1y1sqLgVi1VhjVkHsUoEsbI_0LpXMuGvnzQ";

    [Fact]
    public void CifraIgualAoExemploDaRfc8291()
    {
        using var chaveDoServidor = CriptografiaDoPush.ImportarChave(
            Base64Url.Ler(PrivadaDoServidor), Base64Url.Ler(PublicaDoServidor));

        var corpo = CriptografiaDoPush.Cifrar(
            Base64Url.Ler(Texto), Base64Url.Ler(PublicaDoCelular),
            Base64Url.Ler(Autenticacao), chaveDoServidor, Base64Url.Ler(Sal));

        Assert.Equal(
            Base64Url.Ler(Cabecalho).Concat(Base64Url.Ler(Cifrado)).ToArray(),
            corpo);
    }

    [Fact]
    public void ChaveNovaCifraDiferenteACadaVez()
    {
        using var celular = ECDiffieHellman.Create(ECCurve.NamedCurves.nistP256);
        var publicaDoCelular = CriptografiaDoPush.PublicaSemCompressao(celular);
        var autenticacao = RandomNumberGenerator.GetBytes(16);
        var texto = Encoding.UTF8.GetBytes("{\"titulo\":\"Pedido novo\"}");

        var um = CriptografiaDoPush.Cifrar(texto, publicaDoCelular, autenticacao);
        var outro = CriptografiaDoPush.Cifrar(texto, publicaDoCelular, autenticacao);

        Assert.NotEqual(um, outro);
        Assert.Equal(86 + texto.Length + 1 + 16, um.Length);
    }

    [Fact]
    public void AssinaturaVapidValeParaOServicoDoCelular()
    {
        using var vapid = ECDsa.Create(ECCurve.NamedCurves.nistP256);
        var agora = DateTimeOffset.FromUnixTimeSeconds(1_800_000_000);

        var cabecalho = CriptografiaDoPush.AutorizacaoVapid(
            new Uri("https://fcm.googleapis.com/fcm/send/abc"), vapid, agora);

        Assert.StartsWith("vapid t=", cabecalho);
        var partes = cabecalho["vapid t=".Length..].Split(", k=");
        var jwt = partes[0].Split('.');
        Assert.True(vapid.VerifyData(
            Encoding.ASCII.GetBytes($"{jwt[0]}.{jwt[1]}"), Base64Url.Ler(jwt[2]),
            HashAlgorithmName.SHA256));
        var declaracoes = JsonDocument.Parse(Base64Url.Ler(jwt[1])).RootElement;
        Assert.Equal("https://fcm.googleapis.com", declaracoes.GetProperty("aud").GetString());
        Assert.Equal(1_800_000_000 + 12 * 3600, declaracoes.GetProperty("exp").GetInt64());
        Assert.StartsWith("https://", declaracoes.GetProperty("sub").GetString());
        Assert.Equal(Base64Url.Escrever(CriptografiaDoPush.PublicaSemCompressao(vapid)), partes[1]);
    }
}
