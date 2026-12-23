import 'package:flutter/material.dart';
import 'package:tabloide_core/src/widgets/app_aviso.dart';

/// Alerta do QR Code da filial desligado (RN80).
class AppAvisoFilialForaDoAr extends StatelessWidget {
  const AppAvisoFilialForaDoAr({super.key});

  @override
  Widget build(BuildContext context) => const AppAviso(
    tipo: TipoAviso.alerta,
    mensagem:
        'A página desta filial está fora do ar. '
        'Ative o QR Code da filial para voltar.',
  );
}
