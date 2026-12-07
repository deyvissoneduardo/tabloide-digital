import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tabloide_core/tabloide_core.dart';
import 'package:url_launcher/url_launcher.dart';

enum ResultadoCompartilhar { compartilhado, copiado }

class LinkServiceWeb {
  LinkServiceWeb({
    required this._analytics,
    Future<bool> Function(Uri url)? abrirUrl,
    Future<ShareResult> Function(ShareParams params)? compartilharNoSistema,
  }) : _abrirUrl =
           abrirUrl ?? ((url) => launchUrl(url, webOnlyWindowName: '_blank')),
       _compartilhar = compartilharNoSistema ?? SharePlus.instance.share;

  final Analytics _analytics;

  final Future<bool> Function(Uri url) _abrirUrl;

  final Future<ShareResult> Function(ShareParams params) _compartilhar;

  Future<bool> abrir(String url) async {
    final bool aberto;
    try {
      aberto = await _abrirUrl(Uri.parse(url));
    } on Exception {
      return false;
    }
    if (aberto) await _analytics.registrarEvento(EventoAnalytics.linkAberto);
    return aberto;
  }

  Future<void> copiar(String url) =>
      Clipboard.setData(ClipboardData(text: url));

  Future<ResultadoCompartilhar> compartilhar(String texto, String url) async {
    try {
      await _compartilhar(
        ShareParams(text: texto, mailToFallbackEnabled: false),
      );
    } on Object {
      await copiar(url);
      await _registrarCompartilhamento(ResultadoCompartilhar.copiado);
      return ResultadoCompartilhar.copiado;
    }
    await _registrarCompartilhamento(ResultadoCompartilhar.compartilhado);
    return ResultadoCompartilhar.compartilhado;
  }

  Future<void> _registrarCompartilhamento(ResultadoCompartilhar resultado) =>
      _analytics.registrarEvento(
        EventoAnalytics.linkCompartilhado,
        parametros: {'resultado': resultado.name},
      );
}
