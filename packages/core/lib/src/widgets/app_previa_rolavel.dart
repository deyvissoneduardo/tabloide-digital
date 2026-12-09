import 'package:flutter/material.dart';
import 'package:tabloide_core/src/theme/app_espacamentos.dart';
import 'package:tabloide_core/src/theme/app_layout.dart';
import 'package:tabloide_core/src/widgets/app_previa_botao_whatsapp.dart';

/// Área rolável da prévia. Com `aoAbrirWhatsapp`, o botão de WhatsApp fica
/// fixo no canto inferior direito da prévia, por cima do conteúdo, como o
/// botão flutuante da página pública (RN63).
class AppPreviaRolavel extends StatelessWidget {
  const AppPreviaRolavel({
    super.key,
    required this.previa,
    this.aoAbrirWhatsapp,
  });

  final Widget previa;

  final VoidCallback? aoAbrirWhatsapp;

  @override
  Widget build(BuildContext context) {
    final aoAbrirWhatsapp = this.aoAbrirWhatsapp;
    return Stack(
      children: [
        Positioned.fill(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppEspacamentos.md),
            child: previa,
          ),
        ),
        if (aoAbrirWhatsapp != null)
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(AppEspacamentos.md),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppLayout.larguraPrevia,
                  ),
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: Padding(
                      padding: const EdgeInsets.all(AppEspacamentos.md),
                      child: AppPreviaBotaoWhatsapp(aoTocar: aoAbrirWhatsapp),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
