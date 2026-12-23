import 'package:flutter/material.dart';
import 'package:tabloide_core/src/features/home/home_estado.dart';

/// Escala máxima que a `NavigationBar` aplica aos rótulos.
const _escalaMaxima = 1.3;

/// Menu de baixo do painel. Se algum rótulo não couber numa linha, todos os
/// itens ficam só com o ícone; o nome continua no tooltip e no leitor de tela.
class AppBarraSecoes extends StatelessWidget {
  const AppBarraSecoes({
    super.key,
    required this.secoes,
    required this.secao,
    required this.aoSelecionar,
  });

  final List<SecaoPainel> secoes;

  final SecaoPainel secao;

  /// Recebe a posição em [secoes].
  final ValueChanged<int> aoSelecionar;

  bool _rotulosCabem(BuildContext context, double larguraDoItem) {
    final estilo = Theme.of(context).textTheme.labelMedium;
    final escala = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _escalaMaxima);
    return secoes.every((secao) {
      final medida = TextPainter(
        text: TextSpan(text: secao.titulo, style: estilo),
        textDirection: Directionality.of(context),
        textScaler: escala,
        maxLines: 1,
      )..layout();
      final cabe = medida.width <= larguraDoItem;
      medida.dispose();
      return cabe;
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, espaco) => NavigationBar(
      labelBehavior: _rotulosCabem(context, espaco.maxWidth / secoes.length)
          ? NavigationDestinationLabelBehavior.alwaysShow
          : NavigationDestinationLabelBehavior.alwaysHide,
      selectedIndex: secoes.indexOf(secao),
      onDestinationSelected: aoSelecionar,
      destinations: [
        for (final secao in secoes)
          NavigationDestination(
            icon: Icon(secao.icone),
            selectedIcon: Icon(secao.iconeSelecionado),
            label: secao.titulo,
          ),
      ],
    ),
  );
}
