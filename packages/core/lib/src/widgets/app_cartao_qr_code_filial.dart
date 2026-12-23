import 'package:flutter/material.dart';
import 'package:tabloide_core/src/theme/app_espacamentos.dart';
import 'package:tabloide_core/src/theme/app_raios.dart';
import 'package:tabloide_core/src/widgets/app_aviso_filial_fora_do_ar.dart';

class AppCartaoQrCodeFilial extends StatelessWidget {
  const AppCartaoQrCodeFilial({
    super.key,
    required this.ativo,
    required this.aoMudar,
  });

  final bool ativo;

  /// `null` = chave travada (mudança em andamento).
  final ValueChanged<bool>? aoMudar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: AppRaios.bordaMd,
        side: BorderSide(color: cores.primary),
      ),
      child: Column(
        children: [
          SwitchListTile(
            secondary: Icon(Icons.qr_code_2, color: cores.primary),
            title: const Text('QR Code da filial'),
            subtitle: const Text('Abre a página da filial'),
            value: ativo,
            onChanged: aoMudar,
          ),
          if (!ativo)
            const Padding(
              padding: EdgeInsets.only(
                left: AppEspacamentos.md,
                right: AppEspacamentos.md,
                bottom: AppEspacamentos.md,
              ),
              child: AppAvisoFilialForaDoAr(),
            ),
        ],
      ),
    );
  }
}
