import 'package:flutter/material.dart';

import '../infraestrutura/api_toca_essa.dart';
import '../infraestrutura/avisos_no_celular.dart';
import '../tema/tema_toca_essa.dart';
import 'componentes.dart';

/// "Avisar pedidos novos" no grupo Conta do perfil do artista: o celular
/// avisa cada pedido mesmo com o app fechado. No iPhone, só instalado.
class LinhaAvisosDePedidos extends StatefulWidget {
  LinhaAvisosDePedidos({super.key, required this.api, AvisosDoNavegador? avisos})
      : avisos = avisos ?? avisosDoNavegador();

  final ApiTocaEssa api;
  final AvisosDoNavegador avisos;

  @override
  State<LinhaAvisosDePedidos> createState() => _LinhaAvisosDePedidosState();
}

class _LinhaAvisosDePedidosState extends State<LinhaAvisosDePedidos> {
  bool _ligado = false;
  bool _mudando = false;

  @override
  void initState() {
    super.initState();
    _conferir();
  }

  /// Já inscrito: confirma com o servidor (conta trocada, banco novo).
  Future<void> _conferir() async {
    try {
      final endereco = await widget.avisos.enderecoAtual();
      if (endereco == null) return;
      if (mounted) setState(() => _ligado = true);
      final inscricao = await widget.avisos
          .inscrever(await widget.api.obterChaveDosAvisos());
      if (inscricao != null) await widget.api.inscreverArtistaNosAvisos(inscricao);
    } catch (_) {
      // Sem rede agora: confere na próxima vez.
    }
  }

  Future<void> _mudar(bool ligar) async {
    setState(() => _mudando = true);
    try {
      ligar ? await _ligar() : await _desligar();
    } catch (erro) {
      if (mounted) mostrarErro(context, erro);
    } finally {
      if (mounted) setState(() => _mudando = false);
    }
  }

  Future<void> _ligar() async {
    final inscricao = await widget.avisos
        .inscrever(await widget.api.obterChaveDosAvisos());
    if (inscricao == null) {
      if (mounted) {
        mostrarErro(context,
            'Os avisos estão bloqueados. Libere nas configurações do navegador.');
      }
      return;
    }
    await widget.api.inscreverArtistaNosAvisos(inscricao);
    if (mounted) setState(() => _ligado = true);
  }

  Future<void> _desligar() async {
    final endereco = await widget.avisos.enderecoAtual();
    if (endereco != null) await widget.api.cancelarAvisosDoArtista(endereco);
    await widget.avisos.cancelar();
    if (mounted) setState(() => _ligado = false);
  }

  @override
  Widget build(BuildContext context) {
    final avisos = widget.avisos;
    if (!avisos.suportado && !avisos.precisaInstalar) {
      return const SizedBox.shrink();
    }
    const icone = Icon(Icons.notifications_active_outlined,
        size: 20, color: CoresTocaEssa.roxoClaro);
    final secundario = Theme.of(context)
        .textTheme
        .bodyMedium
        ?.copyWith(color: CoresTocaEssa.textoSecundario);
    if (!avisos.suportado) {
      return ListTile(
        leading: icone,
        title: const Text('Avisar pedidos novos'),
        subtitle: Text('Instale na Tela de Início para receber', style: secundario),
      );
    }
    return SwitchListTile(
      secondary: icone,
      title: const Text('Avisar pedidos novos'),
      subtitle: Text('Mesmo com o app fechado', style: secundario),
      value: _ligado,
      onChanged: _mudando ? null : _mudar,
    );
  }
}
