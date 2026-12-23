import 'package:flutter/material.dart';
import 'package:tabloide_core/src/features/produtos/models/centavos.dart';
import 'package:tabloide_core/src/features/vigencia/models/data_dia.dart';
import 'package:tabloide_core/src/features/vigencia/models/situacao_vigencia.dart';
import 'package:tabloide_core/src/responses/produto_response.dart';
import 'package:tabloide_core/src/theme/app_espacamentos.dart';
import 'package:tabloide_core/src/theme/app_icones.dart';
import 'package:tabloide_core/src/theme/app_raios.dart';
import 'package:tabloide_core/src/widgets/app_selo_vigencia.dart';

enum AcaoProduto { editar, link, excluir }

class AppCartaoProduto extends StatelessWidget {
  const AppCartaoProduto({
    super.key,
    required this.produto,
    this.aoTocar,
    this.aoEscolherAcao,
  });

  final ProdutoResponse produto;
  final VoidCallback? aoTocar;
  final ValueChanged<AcaoProduto>? aoEscolherAcao;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final vigencia = produto.vigencia;
    final promocional = Centavos.formatar(produto.precoPromocionalCentavos);
    final validade = switch (vigencia.dataLimite) {
      final limite? => 'válido até ${DataDia.curta(limite)}',
      null => 'sem data limite',
    };
    final quantidade = produto.quantidade;
    final urlFoto = produto.urlFoto;
    final semFoto = Icon(
      Icons.sell_outlined,
      size: AppIcones.destaque,
      color: cores.onSurfaceVariant,
    );
    final aoEscolherAcao = this.aoEscolherAcao;
    return Card(
      child: ListTile(
        onTap: aoTocar,
        isThreeLine: true,
        leading: ClipRRect(
          borderRadius: AppRaios.bordaSm,
          child: urlFoto == null
              ? semFoto
              : Image.network(
                  urlFoto,
                  width: AppIcones.destaque,
                  height: AppIcones.destaque,
                  fit: BoxFit.cover,
                  semanticLabel: 'Foto de ${produto.nome}',
                  errorBuilder: (_, _, _) => semFoto,
                ),
        ),
        title: Text(
          quantidade == null ? produto.nome : '${produto.nome} · $quantidade',
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(switch (produto.precoOriginalCentavos) {
              final original? =>
                'de ${Centavos.formatar(original)} por $promocional',
              null => promocional,
            }),
            const SizedBox(height: AppEspacamentos.xs),
            Wrap(
              spacing: AppEspacamentos.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppSeloVigencia(situacao: vigencia.situacao),
                Text(switch (vigencia.situacao) {
                  SituacaoVigencia.vigente => validade,
                  SituacaoVigencia.agendado =>
                    'começa em ${DataDia.completa(vigencia.dataInicio)} · $validade',
                  SituacaoVigencia.vencido => switch (vigencia.dataLimite) {
                    final limite? => 'venceu em ${DataDia.completa(limite)}',
                    null => validade,
                  },
                }),
              ],
            ),
          ],
        ),
        trailing: aoEscolherAcao == null
            ? null
            : PopupMenuButton<AcaoProduto>(
                tooltip: 'Ações do produto ${produto.nome}',
                onSelected: aoEscolherAcao,
                itemBuilder: (_) => [
                  if (vigencia.editavel)
                    const PopupMenuItem(
                      value: AcaoProduto.editar,
                      child: Text('Editar'),
                    ),
                  if (produto.link != null)
                    const PopupMenuItem(
                      value: AcaoProduto.link,
                      child: Text('Link e QR Code'),
                    ),
                  const PopupMenuItem(
                    value: AcaoProduto.excluir,
                    child: Text('Excluir'),
                  ),
                ],
              ),
      ),
    );
  }
}
