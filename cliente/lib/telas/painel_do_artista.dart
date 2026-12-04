import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../dominio/modelos.dart';
import '../infraestrutura/api_toca_essa.dart';
import '../infraestrutura/baixar_arquivo.dart';
import '../infraestrutura/link_publico.dart';
import '../tema/tema_toca_essa.dart';
import 'cartao_do_codigo.dart';
import 'chip_de_pedidos.dart';
import 'ingresso_do_show.dart';
import 'saudacao_do_painel.dart';
import 'componentes.dart';
import 'componentes_ao_vivo.dart';
import 'navegacao_flutuante.dart';
import 'componentes_vidro.dart';
import 'componentes_formulario.dart';
import 'componentes_lista.dart';
import 'componentes_movimento.dart';
import 'avisos_de_pedidos.dart';
import 'instalar_app.dart';
import 'aviso_de_musico_novo.dart';
import 'convites_do_musico.dart';
import 'letra_na_tv_do_artista.dart';
import 'meu_qr_fixo.dart';
import 'musicos_da_noite_do_dono.dart';
import 'novidades_do_app.dart';
import 'stories_do_show.dart';
import 'componentes_memoria.dart';
import 'perfil_participante.dart';
import 'escala_do_louvor.dart';
import 'estatisticas_da_apresentacao.dart';
import 'faixa_do_relogio.dart';
import 'fila_musical_artista.dart';
import 'noite_de_karaoke_dono.dart';
import 'fundo_toca_essa.dart';
import 'setlist_do_artista.dart';
import 'gerenciar_repertorios.dart';
import 'tocar_musicas.dart';

part 'painel_do_artista_estado.dart';
part 'painel_do_artista_acoes_perfil.dart';
part 'painel_do_artista_acoes_apresentacao.dart';
part 'painel_do_artista_construcao.dart';
part 'painel_do_artista_aba_perfil.dart';
part 'painel_do_artista_previa_perfil.dart';
part 'painel_do_artista_perfil_publico.dart';
part 'painel_do_artista_galera.dart';
part 'painel_do_artista_inicio.dart';
part 'painel_do_artista_apresentacao.dart';
part 'componentes_painel_progresso.dart';
part 'componentes_painel_inicio.dart';
part 'componentes_painel_lista.dart';
part 'componentes_painel_apresentacao.dart';
part 'formulario_apresentacao.dart';
part 'codigo_da_apresentacao.dart';
part 'codigo_da_apresentacao_cartao.dart';

enum _FiltroApresentacoes { proximas, historico }

// Onde o artista parou, guardado no aparelho para sobreviver a um recarregar.
const _chaveApresentacaoAberta = 'painel_apresentacao_aberta';
const _chaveAbaAberta = 'painel_aba_aberta';

/// Telas do painel: o início e o perfil ficam fora de uma apresentação;
/// as demais são as abas de uma apresentação aberta.
enum _AbaPainel {
  inicio,
  perfil,
  fila,
  escala,
  karaoke,
  setlist,
  estatisticas,
  mais
}

const _abasDaApresentacao = [
  _AbaPainel.fila,
  _AbaPainel.setlist,
  _AbaPainel.estatisticas,
  _AbaPainel.mais,
];

// No louvor não há pedidos: a escala de quem canta toma o lugar da fila.
const _abasDoLouvor = [_AbaPainel.escala, _AbaPainel.setlist, _AbaPainel.mais];

// Encerrado, o louvor ganha a retrospectiva (a aba das estatísticas).
const _abasDoLouvorEncerrado = [
  _AbaPainel.escala,
  _AbaPainel.setlist,
  _AbaPainel.estatisticas,
  _AbaPainel.mais,
];

// No karaokê a noite (galera e ordem) é tudo; o QR fica na aba Mais.
const _abasDoKaraoke = [_AbaPainel.karaoke, _AbaPainel.mais];

List<_AbaPainel> _abasDe(Apresentacao? apresentacao) =>
    switch (apresentacao?.tipo) {
      TipoApresentacao.louvor =>
        apresentacao?.status == StatusApresentacao.encerrada
            ? _abasDoLouvorEncerrado
            : _abasDoLouvor,
      TipoApresentacao.karaoke => _abasDoKaraoke,
      _ => _abasDaApresentacao,
    };

class PainelDoArtista extends StatefulWidget {
  const PainelDoArtista({
    super.key,
    required this.api,
    required this.conta,
    required this.sair,
  });
  final ApiTocaEssa api;
  final ContaArtista conta;
  final Future<void> Function() sair;

  @override
  State<PainelDoArtista> createState() => _PainelDoArtistaState();
}
