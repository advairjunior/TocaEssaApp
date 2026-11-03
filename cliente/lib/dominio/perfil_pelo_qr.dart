/// O que o público recebe ao abrir o QR fixo do artista: o perfil e o show
/// que o link abre agora (nulo sem show em andamento nem agendado).
class PerfilPeloQr {
  const PerfilPeloQr({
    required this.nomeArtistico,
    this.fotoUrl,
    this.instagram,
    this.whatsapp,
    this.codigoDoShow,
    this.dataDoShow,
  });

  factory PerfilPeloQr.deJson(Map<String, dynamic> json) => PerfilPeloQr(
        nomeArtistico: json['nomeArtistico'] as String,
        fotoUrl: json['fotoUrl'] as String?,
        instagram: json['instagram'] as String?,
        whatsapp: json['whatsapp'] as String?,
        codigoDoShow: json['codigoDoShow'] as String?,
        dataDoShow: switch (json['dataDoShow']) {
          final String data => DateTime.parse(data),
          _ => null,
        },
      );

  final String nomeArtistico;
  final String? fotoUrl;
  final String? instagram;
  final String? whatsapp;
  final String? codigoDoShow;
  final DateTime? dataDoShow;
}
