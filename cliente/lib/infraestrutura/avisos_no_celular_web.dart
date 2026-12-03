import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart';

import 'avisos_no_celular.dart';
import 'instalacao_do_app.dart';

AvisosDoNavegador criarAvisosDoNavegador() => _AvisosWeb();

/// Web Push pelo service worker do TocaEssa (web/sw_toca_essa.js), que
/// mostra o aviso que chega.
class _AvisosWeb implements AvisosDoNavegador {
  final _instalacao = instalacaoDoNavegador();

  @override
  bool get suportado =>
      globalContext.has('PushManager') &&
      globalContext.has('Notification') &&
      (window.navigator as JSObject).has('serviceWorker');

  @override
  bool get precisaInstalar =>
      !suportado && _instalacao.iPhone && !_instalacao.instalado;

  Future<ServiceWorkerRegistration> get _registro async =>
      window.navigator.serviceWorker.ready.toDart;

  Future<PushSubscription?> _inscricaoAtual() async =>
      (await _registro).pushManager.getSubscription().toDart;

  @override
  Future<String?> enderecoAtual() async {
    if (!suportado || Notification.permission != 'granted') return null;
    return (await _inscricaoAtual())?.endpoint;
  }

  @override
  Future<InscricaoNoCelular?> inscrever(String chavePublica) async {
    if (!suportado) return null;
    final permissao = (await Notification.requestPermission().toDart).toDart;
    if (permissao != 'granted') return null;
    final registro = await _registro;
    final inscricao = await registro.pushManager
        .subscribe(PushSubscriptionOptionsInit(
          userVisibleOnly: true,
          applicationServerKey: _lerBase64Url(chavePublica).toJS,
        ))
        .toDart;
    return InscricaoNoCelular(
      endpoint: inscricao.endpoint,
      p256dh: _chave(inscricao, 'p256dh'),
      auth: _chave(inscricao, 'auth'),
    );
  }

  @override
  Future<void> cancelar() async {
    if (!suportado) return;
    await (await _inscricaoAtual())?.unsubscribe().toDart;
  }

  static String _chave(PushSubscription inscricao, String nome) =>
      base64Url
          .encode(inscricao.getKey(nome)!.toDart.asUint8List())
          .replaceAll('=', '');

  static Uint8List _lerBase64Url(String texto) =>
      base64Url.decode(texto.padRight((texto.length + 3) ~/ 4 * 4, '='));
}
