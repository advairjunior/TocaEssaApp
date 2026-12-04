import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../infraestrutura/api_toca_essa.dart';
import '../infraestrutura/compartilhar_link.dart';
import '../infraestrutura/link_publico.dart';
import '../tema/tema_toca_essa.dart';
import 'componentes.dart';
import 'componentes_vidro.dart';

/// "Meu QR fixo" no menu da conta: um QR que nunca muda, para a plaquinha,
/// o adesivo do violão e a bio. Ele abre o show de hoje ou o próximo, e o
/// público já pode pedir antes de o show começar.
class MeuQrFixo extends StatefulWidget {
  const MeuQrFixo({
    super.key,
    required this.api,
    this.compartilhar = compartilharNoAparelho,
  });

  final ApiTocaEssa api;
  // Janela de compartilhar do aparelho; falso onde não existe.
  final Future<bool> Function(String titulo, String url) compartilhar;

  @override
  State<MeuQrFixo> createState() => _MeuQrFixoState();
}

class _MeuQrFixoState extends State<MeuQrFixo> {
  String? _link;
  String? _aviso;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final codigo = await widget.api.obterCodigoFixo();
      if (mounted) setState(() => _link = linkDoArtista(codigo));
    } on FalhaNaApi catch (falha) {
      if (mounted) setState(() => _aviso = falha.mensagem);
    } catch (_) {
      if (mounted) {
        setState(() => _aviso =
            'Não deu para abrir o QR. Confira a internet e tente de novo.');
      }
    }
  }

  Future<void> _compartilhar(String link) async {
    final avisos = ScaffoldMessenger.of(context);
    if (await widget.compartilhar('Peça sua música', link)) return;
    await Clipboard.setData(ClipboardData(text: link));
    avisos.showSnackBar(const SnackBar(content: Text('Link copiado.')));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        // O fundo de palco sobe por trás do topo: sem faixa preta.
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: const Text('Meu QR fixo'),
        ),
        body: FundoNoturno(child: ConteudoMobile(filho: _conteudo(context))),
      );

  Widget _conteudo(BuildContext context) {
    final link = _link;
    if (link == null) {
      return Center(
          child: _aviso == null
              ? const CircularProgressIndicator()
              : Text(_aviso!, textAlign: TextAlign.center));
    }
    final texto = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Abre o show de hoje ou o próximo. Imprima uma vez: '
          'vale para todos os shows.',
          textAlign: TextAlign.center,
          style:
              texto.bodyMedium?.copyWith(color: CoresTocaEssa.textoSecundario),
        ),
        const SizedBox(height: EspacoTocaEssa.grande),
        // O quadro do QR continua branco: a câmera precisa do contraste.
        CartaoVidro(
          raio: 28,
          atras: const FeixesDeLuz(),
          preenchimento: const EdgeInsets.all(EspacoTocaEssa.grande),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  padding: const EdgeInsets.all(EspacoTocaEssa.base),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: QrImageView(data: link, size: 220),
                ),
              ),
              const SizedBox(height: EspacoTocaEssa.base),
              SelectableText(link,
                  textAlign: TextAlign.center,
                  style: TipografiaTocaEssa.numeros.copyWith(
                      fontSize: 13, color: CoresTocaEssa.textoSecundario)),
            ],
          ),
        ),
        const SizedBox(height: EspacoTocaEssa.grande),
        FilledButton.icon(
          onPressed: () => _compartilhar(link),
          icon: const Icon(Icons.ios_share_rounded),
          label: const Text('Compartilhar'),
        ),
      ],
    );
  }
}
