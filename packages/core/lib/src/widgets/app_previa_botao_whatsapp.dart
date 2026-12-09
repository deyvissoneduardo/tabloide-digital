import 'package:flutter/material.dart';
import 'package:tabloide_core/src/theme/app_cores.dart';
import 'package:tabloide_core/src/theme/app_espacamentos.dart';

/// Botão flutuante de WhatsApp da prévia, como o da página pública (RN63).
class AppPreviaBotaoWhatsapp extends StatelessWidget {
  const AppPreviaBotaoWhatsapp({super.key, this.aoTocar});

  static const tamanho = AppEspacamentos.xl + AppEspacamentos.lg;

  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Conversar no WhatsApp',
      child: Material(
        color: AppCores.whatsapp,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: aoTocar,
          child: const SizedBox.square(
            dimension: tamanho,
            child: Icon(Icons.chat, color: AppCores.sobreWhatsapp),
          ),
        ),
      ),
    );
  }
}
