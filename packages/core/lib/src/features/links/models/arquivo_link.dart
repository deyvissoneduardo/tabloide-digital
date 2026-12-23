import 'dart:typed_data';

import 'package:tabloide_core/src/features/links/models/formato_qr_code.dart';

const _semAcento = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', //
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', //
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', //
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', //
  'ç': 'c', 'ñ': 'n',
};

const _maximoNome = 60;

/// Arquivo pronto para baixar, salvar ou compartilhar.
final class ArquivoLink {
  const ArquivoLink({
    required this.bytes,
    required this.nome,
    required this.tipoMime,
  });

  ArquivoLink.qrCode(String item, FormatoQrCode formato, Uint8List bytes)
    : this(
        bytes: bytes,
        nome: 'qrcode-${nomeSeguro(item)}.${formato.name}',
        tipoMime: formato.tipoMime,
      );

  ArquivoLink.etiqueta(String item, Uint8List bytes)
    : this(
        bytes: bytes,
        nome: 'etiqueta-${nomeSeguro(item)}.pdf',
        tipoMime: 'application/pdf',
      );

  final Uint8List bytes;

  final String nome;

  final String tipoMime;

  /// Nome do item sem acento, espaço nem símbolo: "Café 500g" → "cafe-500g".
  static String nomeSeguro(String item) {
    final letras = [
      for (final letra in item.toLowerCase().split(''))
        _semAcento[letra] ?? letra,
    ].join();
    final seguro = letras.replaceAll(RegExp('[^a-z0-9]+'), '-');
    final curto = seguro.length > _maximoNome
        ? seguro.substring(0, _maximoNome)
        : seguro;
    final limpo = curto.replaceAll(RegExp(r'^-+|-+$'), '');
    return limpo.isEmpty ? 'item' : limpo;
  }
}
