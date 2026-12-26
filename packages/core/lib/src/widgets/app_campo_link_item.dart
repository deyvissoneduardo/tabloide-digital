import 'package:flutter/material.dart';
import 'package:tabloide_core/src/features/links/models/tipo_link.dart';

class AppCampoLinkItem extends StatelessWidget {
  const AppCampoLinkItem({
    super.key,
    required this.tipo,
    required this.valor,
    required this.jaTinhaLink,
    required this.aoMudar,
    this.filialNoAr = true,
    this.habilitado = true,
  });

  final TipoLink tipo;

  final bool valor;

  /// O item já está salvo com link: desligar muda a ajuda.
  final bool jaTinhaLink;

  final ValueChanged<bool> aoMudar;

  /// Com o QR Code da filial desligado, nenhum impresso abre (RN80).
  final bool filialNoAr;

  final bool habilitado;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(switch (tipo) {
      TipoLink.produto => 'Link e QR Code deste produto',
      TipoLink.categoria => 'Link e QR Code desta categoria',
    }),
    subtitle: Text(switch (tipo) {
      _ when jaTinhaLink && !valor && !filialNoAr =>
        'A página da filial está fora do ar. '
            'O QR Code impresso só volta a abrir quando o QR Code da filial for ativado.',
      _ when jaTinhaLink && !valor =>
        'O QR Code impresso vai abrir a página da filial. '
            'Se você ligar de novo, ele volta a funcionar.',
      TipoLink.produto =>
        'Quando a oferta terminar, o QR Code mostra as ofertas da filial. '
            'Para um QR Code permanente, use o da categoria.',
      TipoLink.categoria =>
        'Mostra sempre os produtos vigentes desta categoria.',
    }),
    value: valor,
    onChanged: habilitado ? aoMudar : null,
  );
}
