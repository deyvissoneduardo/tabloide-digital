import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:tabloide_core/src/theme/app_espacamentos.dart';
import 'package:tabloide_core/src/theme/app_icones.dart';
import 'package:tabloide_core/src/theme/app_layout.dart';
import 'package:tabloide_core/src/widgets/esqueleto.dart';

class AppImagemQrCode extends StatelessWidget {
  const AppImagemQrCode({
    super.key,
    required this.qrCode,
    required this.descricao,
    this.falhou = false,
  });

  /// PNG do QR Code; `null` = carregando.
  final Uint8List? qrCode;

  final String descricao;

  final bool falhou;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return SizedBox.square(
      dimension: AppLayout.ladoQrCode,
      child: switch ((qrCode, falhou)) {
        (_, true) => Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.qr_code_2,
              size: AppIcones.destaque,
              color: cores.onSurfaceVariant,
            ),
            const SizedBox(height: AppEspacamentos.xs),
            Text(
              'QR Code indisponível',
              textAlign: TextAlign.center,
              style: tema.textTheme.bodySmall?.copyWith(
                color: cores.onSurfaceVariant,
              ),
            ),
          ],
        ),
        (final png?, false) => Image.memory(
          png,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.none,
          semanticLabel: descricao,
        ),
        (null, false) => const Esqueleto(
          altura: AppLayout.ladoQrCode,
          largura: AppLayout.ladoQrCode,
        ),
      },
    );
  }
}
