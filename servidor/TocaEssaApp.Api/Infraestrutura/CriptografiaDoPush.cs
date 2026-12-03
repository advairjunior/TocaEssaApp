using System.Buffers.Binary;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;

namespace TocaEssaApp.Api.Infraestrutura;

/// Base64 sem preenchimento e com "-" e "_", como o navegador entrega as
/// chaves da inscrição.
internal static class Base64Url
{
    public static byte[] Ler(string texto)
    {
        var normal = texto.Replace('-', '+').Replace('_', '/');
        return Convert.FromBase64String(normal.PadRight(normal.Length + (4 - normal.Length % 4) % 4, '='));
    }

    public static string Escrever(byte[] dados) =>
        Convert.ToBase64String(dados).TrimEnd('=').Replace('+', '-').Replace('/', '_');
}

/// Aviso no celular pelo Web Push, sem biblioteca: corpo cifrado como manda
/// a RFC 8291 (aes128gcm) e assinatura VAPID (RFC 8292) com a chave do
/// servidor. Tudo do próprio .NET.
internal static class CriptografiaDoPush
{
    private const int TamanhoDoRegistro = 4096;
    // Quem recebe o aviso vê no serviço do celular de onde ele veio.
    private const string Remetente = "https://tocaessaapp.onrender.com";

    public static ECDiffieHellman ImportarChave(byte[] privada, byte[] publica) =>
        ECDiffieHellman.Create(Parametros(privada, publica));

    public static ECDsa ImportarChaveDeAssinatura(byte[] privada, byte[] publica) =>
        ECDsa.Create(Parametros(privada, publica));

    private static ECParameters Parametros(byte[] privada, byte[] publica) => new()
    {
        Curve = ECCurve.NamedCurves.nistP256,
        D = privada,
        Q = new ECPoint { X = publica[1..33], Y = publica[33..65] },
    };

    public static byte[] PublicaSemCompressao(ECAlgorithm chave)
    {
        var ponto = chave.ExportParameters(false).Q;
        return [0x04, .. ponto.X!, .. ponto.Y!];
    }

    public static byte[] PrivadaDe(ECAlgorithm chave) => chave.ExportParameters(true).D!;

    /// Cifra com uma chave e um sal novos a cada aviso.
    public static byte[] Cifrar(byte[] texto, byte[] publicaDoCelular, byte[] autenticacao)
    {
        using var chave = ECDiffieHellman.Create(ECCurve.NamedCurves.nistP256);
        return Cifrar(texto, publicaDoCelular, autenticacao, chave, RandomNumberGenerator.GetBytes(16));
    }

    public static byte[] Cifrar(byte[] texto, byte[] publicaDoCelular, byte[] autenticacao,
        ECDiffieHellman chaveDoServidor, byte[] sal)
    {
        using var celular = ECDiffieHellman.Create(new ECParameters
        {
            Curve = ECCurve.NamedCurves.nistP256,
            Q = new ECPoint { X = publicaDoCelular[1..33], Y = publicaDoCelular[33..65] },
        });
        var publicaDoServidor = PublicaSemCompressao(chaveDoServidor);
        var segredo = chaveDoServidor.DeriveRawSecretAgreement(celular.PublicKey);

        byte[] informacaoDaChave = [.. "WebPush: info\0"u8, .. publicaDoCelular, .. publicaDoServidor];
        var material = HKDF.DeriveKey(HashAlgorithmName.SHA256, segredo, 32, autenticacao, informacaoDaChave);
        var chaveDoConteudo = HKDF.DeriveKey(HashAlgorithmName.SHA256, material, 16, sal,
            "Content-Encoding: aes128gcm\0"u8.ToArray());
        var nonce = HKDF.DeriveKey(HashAlgorithmName.SHA256, material, 12, sal,
            "Content-Encoding: nonce\0"u8.ToArray());

        // Registro único: o texto e o delimitador 0x02 de último registro.
        byte[] aberto = [.. texto, 0x02];
        var cifrado = new byte[aberto.Length];
        var etiqueta = new byte[16];
        using (var aes = new AesGcm(chaveDoConteudo, 16))
            aes.Encrypt(nonce, aberto, cifrado, etiqueta);

        var tamanho = new byte[4];
        BinaryPrimitives.WriteUInt32BigEndian(tamanho, TamanhoDoRegistro);
        return [.. sal, .. tamanho, (byte)publicaDoServidor.Length, .. publicaDoServidor, .. cifrado, .. etiqueta];
    }

    /// Cabeçalho Authorization: JWT ES256 para a origem do serviço, por 12 h.
    public static string AutorizacaoVapid(Uri endereco, ECDsa chave, DateTimeOffset agora)
    {
        var cabecalho = Base64Url.Escrever("{\"typ\":\"JWT\",\"alg\":\"ES256\"}"u8.ToArray());
        var declaracoes = Base64Url.Escrever(JsonSerializer.SerializeToUtf8Bytes(new
        {
            aud = endereco.GetLeftPart(UriPartial.Authority),
            exp = agora.AddHours(12).ToUnixTimeSeconds(),
            sub = Remetente,
        }));
        var assinatura = chave.SignData(Encoding.ASCII.GetBytes($"{cabecalho}.{declaracoes}"),
            HashAlgorithmName.SHA256);
        return $"vapid t={cabecalho}.{declaracoes}.{Base64Url.Escrever(assinatura)}, " +
            $"k={Base64Url.Escrever(PublicaSemCompressao(chave))}";
    }
}
