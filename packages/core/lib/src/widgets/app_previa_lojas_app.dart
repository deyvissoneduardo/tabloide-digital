import 'package:flutter/material.dart';
import 'package:tabloide_core/src/responses/configuracao_pagina_response.dart';
import 'package:tabloide_core/src/theme/app_cores_pagina.dart';
import 'package:tabloide_core/src/theme/app_espacamentos.dart';
import 'package:tabloide_core/src/theme/app_icones.dart';
import 'package:tabloide_core/src/theme/app_layout.dart';
import 'package:tabloide_core/src/theme/app_raios.dart';

/// Botões das lojas de aplicativos da prévia, como os da página pública
/// (RN69). Sem loja liberada e com link, não ocupa espaço.
class AppPreviaLojasApp extends StatelessWidget {
  const AppPreviaLojasApp({
    super.key,
    required this.lojas,
    required this.cores,
    this.aoAbrir,
  });

  final LojasAppResponse lojas;

  final AppCoresPagina cores;

  /// Recebe o link da loja tocada.
  final ValueChanged<String>? aoAbrir;

  @override
  Widget build(BuildContext context) {
    final aoAbrir = this.aoAbrir;
    final botoes = [
      for (final (url, icone, chamada, loja) in [
        (lojas.android.urlVisivel, Icons.shop, 'Baixar no', 'Google Play'),
        (lojas.ios.urlVisivel, Icons.apple, 'Baixar na', 'App Store'),
      ])
        if (url != null)
          _BotaoLoja(
            icone: icone,
            chamada: chamada,
            loja: loja,
            cores: cores,
            aoTocar: aoAbrir == null ? null : () => aoAbrir(url),
          ),
    ];
    if (botoes.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(
        left: AppEspacamentos.md,
        top: AppEspacamentos.md,
        right: AppEspacamentos.md,
      ),
      child: botoes.length == 1
          ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppLayout.larguraBotaoLojaAppPrevia,
                ),
                child: botoes.single,
              ),
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppEspacamentos.sm + AppEspacamentos.xs,
                children: [for (final botao in botoes) Expanded(child: botao)],
              ),
            ),
    );
  }
}

class _BotaoLoja extends StatelessWidget {
  const _BotaoLoja({
    required this.icone,
    required this.chamada,
    required this.loja,
    required this.cores,
    this.aoTocar,
  });

  final IconData icone;

  final String chamada;

  final String loja;

  final AppCoresPagina cores;

  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Material(
      color: cores.primaria,
      borderRadius: AppRaios.bordaMd,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: aoTocar,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppLayout.alvoMinimo),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppEspacamentos.sm + AppEspacamentos.xs,
              vertical: AppEspacamentos.sm,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppEspacamentos.sm,
              children: [
                Icon(icone, size: AppIcones.padrao, color: cores.sobreCor),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          chamada,
                          style: texto.labelSmall?.copyWith(
                            color: cores.sobreCor,
                          ),
                        ),
                        Text(
                          loja,
                          style: texto.titleSmall?.copyWith(
                            color: cores.sobreCor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
