import 'package:flutter/material.dart';
import 'package:tabloide_core/src/features/vigencia/models/situacao_vigencia.dart';
import 'package:tabloide_core/src/theme/app_cores.dart';

class AppSeloVigencia extends StatelessWidget {
  const AppSeloVigencia({super.key, required this.situacao});

  final SituacaoVigencia situacao;

  @override
  Widget build(BuildContext context) {
    final (rotulo, cor) = switch (situacao) {
      SituacaoVigencia.vigente => ('Em vigência', AppCores.sucesso),
      SituacaoVigencia.agendado => ('Agendado', AppCores.info),
      SituacaoVigencia.vencido => ('Vencido', AppCores.erro),
    };
    return Chip(
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: BorderSide(color: cor),
      label: Text(
        rotulo,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: cor),
      ),
    );
  }
}
