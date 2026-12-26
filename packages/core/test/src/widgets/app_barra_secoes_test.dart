import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_core/tabloide_core.dart';

import '../../helpers/montar.dart';

void main() {
  group('Funcionalidade: menu de baixo com rótulos só quando cabem', () {
    final tocadas = <int>[];

    Future<void> montar(
      WidgetTester tester, {
      required double largura,
      double escala = 1,
    }) async {
      tocadas.clear();
      tester.view.physicalSize = Size(largura, 600);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = escala;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(
        montarComMarca(
          AppBarraSecoes(
            secoes: SecaoPainel.values,
            secao: SecaoPainel.inicio,
            aoSelecionar: tocadas.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    NavigationDestinationLabelBehavior? rotulos(WidgetTester tester) =>
        tester.widget<NavigationBar>(find.byType(NavigationBar)).labelBehavior;

    // 720 px dão 120 por item; na fonte de teste "Panfletos" ocupa cerca de 113.
    for (final (largura, escala, esperado) in const [
      (720.0, 1.0, NavigationDestinationLabelBehavior.alwaysShow),
      (320.0, 1.0, NavigationDestinationLabelBehavior.alwaysHide),
      (720.0, 1.3, NavigationDestinationLabelBehavior.alwaysHide),
    ]) {
      testWidgets(
        'Cenário: Dado $largura px e fonte $escala, então os rótulos ficam em ${esperado.name}',
        (tester) async {
          await montar(tester, largura: largura, escala: escala);

          expect(rotulos(tester), esperado);
        },
      );
    }

    testWidgets(
      'Cenário: Dado só os ícones, então cada item mantém o nome no tooltip e o toque devolve a posição',
      (tester) async {
        await montar(tester, largura: 320);

        for (final (i, secao) in SecaoPainel.values.indexed) {
          await tester.tap(find.byTooltip(secao.titulo));
          expect(tocadas.last, i);
        }
      },
    );
  });
}
