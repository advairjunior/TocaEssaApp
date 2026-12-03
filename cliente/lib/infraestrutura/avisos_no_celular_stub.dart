import 'avisos_no_celular.dart';

/// Fora da Web não há Web Push: a opção não aparece.
AvisosDoNavegador criarAvisosDoNavegador() => const _SemAvisos();

class _SemAvisos implements AvisosDoNavegador {
  const _SemAvisos();

  @override
  bool get suportado => false;
  @override
  bool get precisaInstalar => false;
  @override
  Future<String?> enderecoAtual() async => null;
  @override
  Future<InscricaoNoCelular?> inscrever(String chavePublica) async => null;
  @override
  Future<void> cancelar() async {}
}
