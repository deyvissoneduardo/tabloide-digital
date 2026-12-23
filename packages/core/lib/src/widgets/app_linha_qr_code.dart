import 'package:flutter/material.dart';
import 'package:tabloide_core/src/responses/links_filial_response.dart';
import 'package:tabloide_core/src/utils/formatar_numero.dart';

class AppLinhaQrCode extends StatelessWidget {
  const AppLinhaQrCode({
    super.key,
    required this.item,
    required this.aoMudar,
    this.aoTocar,
  });

  final LinkFilialItemResponse item;

  /// `null` = chave travada (mudança em andamento).
  final ValueChanged<bool>? aoMudar;

  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      onTap: aoTocar,
      title: Text(item.nome),
      subtitle: Text(
        [
          ?item.situacao.rotulo,
          '${formatarInteiro(item.acessos)} '
              '${item.acessos == 1 ? 'acesso' : 'acessos'}',
        ].join(' · '),
      ),
      trailing: Semantics(
        label: 'QR Code de ${item.nome}',
        child: Switch(value: item.ativo, onChanged: aoMudar),
      ),
    ),
  );
}
