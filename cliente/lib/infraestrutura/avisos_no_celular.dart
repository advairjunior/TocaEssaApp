import 'avisos_no_celular_stub.dart'
    if (dart.library.js_interop) 'avisos_no_celular_web.dart';

/// O que o servidor precisa para mandar aviso a este celular (Web Push).
class InscricaoNoCelular {
  const InscricaoNoCelular(
      {required this.endpoint, required this.p256dh, required this.auth});

  final String endpoint;
  final String p256dh;
  final String auth;

  Map<String, String> paraJson() =>
      {'endpoint': endpoint, 'p256dh': p256dh, 'auth': auth};
}

/// Avisos do navegador: pedir permissão e inscrever este celular.
abstract interface class AvisosDoNavegador {
  /// O navegador sabe avisar com o app fechado.
  bool get suportado;

  /// No iPhone, só o app instalado na Tela de Início recebe avisos.
  bool get precisaInstalar;

  /// Endereço da inscrição deste celular, se já existe e está permitida.
  Future<String?> enderecoAtual();

  /// Pede permissão (precisa vir de um toque) e inscreve; nulo se a pessoa
  /// ou o navegador recusou.
  Future<InscricaoNoCelular?> inscrever(String chavePublica);

  Future<void> cancelar();
}

AvisosDoNavegador avisosDoNavegador() => criarAvisosDoNavegador();
