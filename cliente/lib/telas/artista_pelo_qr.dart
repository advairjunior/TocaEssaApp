import 'package:flutter/material.dart';

import '../infraestrutura/abrir_url_externa.dart';
import '../infraestrutura/api_toca_essa.dart';
import '../tema/tema_toca_essa.dart';
import 'area_do_publico.dart';
import 'componentes.dart';
import 'componentes_vidro.dart';
import 'fundo_toca_essa.dart';

/// O link `#/a/<código>` do QR fixo do artista (plaquinha, adesivo, bio).
/// Com show em andamento ou agendado, vira a área do público daquele show;
/// sem show, mostra o artista e como encontrá-lo.
class ArtistaPeloQr extends StatefulWidget {
  const ArtistaPeloQr({super.key, required this.api, required this.codigo});

  final ApiTocaEssa api;
  final String codigo;

  @override
  State<ArtistaPeloQr> createState() => _ArtistaPeloQrState();
}

class _ArtistaPeloQrState extends State<ArtistaPeloQr> {
  bool _carregando = true;
  PerfilPeloQr? _artista;
  bool _semConexao = false;

  @override
  void initState() {
    super.initState();
    widget.api.acordar();
    _carregar();
  }

  Future<void> _carregar() async {
    _semConexao = false;
    try {
      _artista = await widget.api.consultarPerfilPeloQr(widget.codigo);
    } catch (_) {
      _semConexao = true;
    }
    if (mounted) setState(() => _carregando = false);
  }

  void _tentarDeNovo() {
    setState(() => _carregando = true);
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    final codigoDoShow = _artista?.codigoDoShow;
    if (codigoDoShow != null) {
      return AreaDoPublico(api: widget.api, codigoInicial: codigoDoShow);
    }
    return Scaffold(
      body: FundoTocaEssa(
        variante: VarianteFundoTocaEssa.bastidores,
        intensidade: IntensidadeFundoTocaEssa.imersiva,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(EspacoTocaEssa.grande),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: _conteudo(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _conteudo(BuildContext context) {
    if (_carregando) {
      return const Column(mainAxisSize: MainAxisSize.min, children: [
        CircularProgressIndicator(),
        AvisoDeDemora(),
      ]);
    }
    final artista = _artista;
    if (artista == null) return _avisoSemArtista();
    return _SemShow(
      artista: artista,
      foto: widget.api.enderecoArquivo(artista.fotoUrl),
    );
  }
}

extension on _ArtistaPeloQrState {
  Widget _avisoSemArtista() => _semConexao
      ? Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AvisoNoPalco(
              icone: Icons.wifi_off_rounded,
              titulo: 'Sem conexão',
              descricao:
                  'Não deu para abrir. Confira a internet e tente de novo.',
            ),
            const SizedBox(height: EspacoTocaEssa.grande),
            OutlinedButton.icon(
              style: EstiloDeBotao.vidroComLuz,
              onPressed: _tentarDeNovo,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Tentar de novo'),
            ),
          ],
        )
      : const AvisoNoPalco(
          icone: Icons.qr_code_2_rounded,
          titulo: 'QR não encontrado',
          descricao: 'Confira o código com o artista.',
        );
}

class _SemShow extends StatelessWidget {
  const _SemShow({required this.artista, required this.foto});

  final PerfilPeloQr artista;
  final String? foto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final instagram = artista.instagram;
    final whatsapp = artista.whatsapp;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // O artista num cartão com luz de palco; os contatos ficam abaixo.
        CartaoVidro(
          raio: 28,
          atras: const FeixesDeLuz(),
          preenchimento: const EdgeInsets.all(EspacoTocaEssa.grande),
          child: Column(
            // Ocupa o cartão todo: foto e nome ficam no meio dele.
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                  child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x66BCB1F1),
                ),
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: CoresTocaEssa.superficieElevada,
                  foregroundImage: foto == null ? null : NetworkImage(foto!),
                  child: const Icon(Icons.mic_rounded,
                      size: 40, color: CoresTocaEssa.roxoClaro),
                ),
              )),
              const SizedBox(height: EspacoTocaEssa.medio),
              Text(artista.nomeArtistico,
                  textAlign: TextAlign.center, style: tema.headlineSmall),
              const SizedBox(height: EspacoTocaEssa.pequeno),
              Text('Nenhum show agendado agora',
                  textAlign: TextAlign.center,
                  style: tema.bodyMedium
                      ?.copyWith(color: CoresTocaEssa.textoSecundario)),
            ],
          ),
        ),
        const SizedBox(height: EspacoTocaEssa.grande),
        if (instagram != null)
          OutlinedButton.icon(
            style: EstiloDeBotao.vidroComLuz,
            onPressed: () => abrirUrlExterna(Uri.https(
                'instagram.com', '/${usuarioDoInstagram(instagram)}')),
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Instagram'),
          ),
        if (instagram != null && whatsapp != null)
          const SizedBox(height: EspacoTocaEssa.pequeno),
        if (whatsapp != null)
          OutlinedButton.icon(
            style: EstiloDeBotao.vidroComLuz,
            onPressed: () => abrirUrlExterna(Uri.https(
                'wa.me', '/${whatsapp.replaceAll(RegExp(r'\D'), '')}')),
            icon: const Icon(Icons.chat_outlined),
            label: const Text('WhatsApp'),
          ),
      ],
    );
  }
}

/// "@advair" ou o link do perfil viram só "advair".
String usuarioDoInstagram(String valor) => valor
    .trim()
    .replaceFirst(RegExp(r'^https?://(www\.)?instagram\.com/'), '')
    .replaceAll('@', '')
    .split('/')
    .first;
