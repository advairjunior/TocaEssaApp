import 'package:toca_essa_app/infraestrutura/avisos_no_celular.dart';

const celularFalso = InscricaoNoCelular(
    endpoint: 'https://fcm.googleapis.com/fcm/send/abc', p256dh: 'P', auth: 'A');

/// Navegador de mentira para os avisos no celular.
class AvisosFalsos implements AvisosDoNavegador {
  AvisosFalsos({
    this.suportado = true,
    this.precisaInstalar = false,
    this.inscrito = false,
    this.aceita = true,
  });

  @override
  final bool suportado;
  @override
  final bool precisaInstalar;
  bool inscrito;
  final bool aceita;
  String? chaveUsada;

  @override
  Future<String?> enderecoAtual() async =>
      inscrito ? celularFalso.endpoint : null;

  @override
  Future<InscricaoNoCelular?> inscrever(String chavePublica) async {
    chaveUsada = chavePublica;
    if (!aceita) return null;
    inscrito = true;
    return celularFalso;
  }

  @override
  Future<void> cancelar() async => inscrito = false;
}
