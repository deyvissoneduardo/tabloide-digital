import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:tabloide_core/src/features/links/models/item_do_link.dart';
import 'package:tabloide_core/src/theme/app_espacamentos.dart';
import 'package:tabloide_core/src/theme/app_icones.dart';
import 'package:tabloide_core/src/theme/app_layout.dart';
import 'package:tabloide_core/src/utils/formatar_numero.dart';
import 'package:tabloide_core/src/widgets/app_aviso.dart';
import 'package:tabloide_core/src/widgets/app_aviso_filial_fora_do_ar.dart';
import 'package:tabloide_core/src/widgets/app_botao_principal.dart';
import 'package:tabloide_core/src/widgets/app_imagem_qr_code.dart';

enum DownloadLink { png, svg, etiqueta }

/// Corpo da tela "Link e QR Code" de um produto ou de uma categoria.
class AppPainelLinkItem extends StatelessWidget {
  const AppPainelLinkItem({
    super.key,
    required this.item,
    required this.nomeFilial,
    required this.qrCode,
    required this.incluirPreco,
    required this.aoMudarPreco,
    required this.aoAbrir,
    required this.aoCopiar,
    required this.aoCompartilhar,
    required this.aoBaixar,
    this.qrCodeFalhou = false,
    this.contaAtiva = true,
    this.filialNoAr = true,
    this.baixando,
  });

  final ItemDoLink item;

  final String nomeFilial;

  final Uint8List? qrCode;

  final bool qrCodeFalhou;

  final bool contaAtiva;

  final bool filialNoAr;

  final bool incluirPreco;

  final ValueChanged<bool> aoMudarPreco;

  final VoidCallback aoAbrir;

  final VoidCallback aoCopiar;

  final VoidCallback aoCompartilhar;

  final ValueChanged<DownloadLink> aoBaixar;

  /// Download em andamento: trava os três botões e mostra o spinner no dele.
  final DownloadLink? baixando;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final apoio = tema.textTheme.bodyMedium?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    final acessos = item.link.acessos;
    const espaco = SizedBox(height: AppEspacamentos.md);
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppEspacamentos.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppLayout.larguraMaximaFormulario,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(item.nome, style: tema.textTheme.titleLarge),
                const SizedBox(height: AppEspacamentos.xs),
                Text(
                  'Filial $nomeFilial · Aberto ${formatarInteiro(acessos)} '
                  '${acessos == 1 ? 'vez' : 'vezes'}',
                  style: apoio,
                ),
                if (!contaAtiva) ...[
                  espaco,
                  const AppAviso(
                    tipo: TipoAviso.alerta,
                    mensagem:
                        'Sua página está fora do ar até a conta ser ativada.',
                  ),
                ],
                if (!filialNoAr) ...[espaco, const AppAvisoFilialForaDoAr()],
                if (item.aviso case final aviso?) ...[
                  espaco,
                  AppAviso(tipo: TipoAviso.info, mensagem: aviso),
                ],
                espaco,
                Center(
                  child: AppImagemQrCode(
                    qrCode: qrCode,
                    falhou: qrCodeFalhou,
                    descricao: 'QR Code de ${item.nome}',
                  ),
                ),
                espaco,
                SelectableText(
                  item.link.url,
                  textAlign: TextAlign.center,
                  style: apoio,
                ),
                espaco,
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppEspacamentos.sm,
                  runSpacing: AppEspacamentos.sm,
                  children: [
                    OutlinedButton.icon(
                      onPressed: aoAbrir,
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Abrir'),
                    ),
                    OutlinedButton.icon(
                      onPressed: aoCopiar,
                      icon: const Icon(Icons.copy_outlined),
                      label: const Text('Copiar link'),
                    ),
                    OutlinedButton.icon(
                      onPressed: aoCompartilhar,
                      icon: const Icon(Icons.share_outlined),
                      label: const Text('Compartilhar link'),
                    ),
                    for (final (download, rotulo) in const [
                      (DownloadLink.png, 'Baixar PNG'),
                      (DownloadLink.svg, 'Baixar SVG'),
                    ])
                      OutlinedButton.icon(
                        onPressed: baixando == null
                            ? () => aoBaixar(download)
                            : null,
                        icon: baixando == download
                            ? SizedBox.square(
                                dimension: AppIcones.pequeno,
                                child: CircularProgressIndicator(
                                  semanticsLabel: rotulo,
                                ),
                              )
                            : const Icon(Icons.download_outlined),
                        label: Text(rotulo),
                      ),
                  ],
                ),
                if (item.podeBaixarEtiqueta) ...[
                  const SizedBox(height: AppEspacamentos.lg),
                  Text(
                    'Etiqueta para imprimir (A6)',
                    style: tema.textTheme.titleMedium,
                  ),
                  if (item.podeIncluirPreco)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Incluir preço'),
                      subtitle: const Text(
                        'Se o preço mudar, imprima de novo.',
                      ),
                      value: incluirPreco,
                      onChanged: baixando == null ? aoMudarPreco : null,
                    ),
                  const SizedBox(height: AppEspacamentos.sm),
                  AppBotaoPrincipal(
                    rotulo: 'Baixar etiqueta',
                    rotuloCarregando: 'Baixando etiqueta',
                    carregando: baixando == DownloadLink.etiqueta,
                    aoPressionar: baixando == null
                        ? () => aoBaixar(DownloadLink.etiqueta)
                        : null,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
