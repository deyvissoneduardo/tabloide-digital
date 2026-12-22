import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_web/tabloide_web.dart';
import 'package:tabloide_core/testing.dart';

import '../../../helpers/montar.dart';

void main() {
  group('Funcionalidade: menu com QR Codes na web (RN82)', () {
    for (final (caso, liberacao, quantidade) in [
      ('nenhuma liberação', const FuncionalidadesResponse(), 5),
      (
        'só produto liberado',
        const FuncionalidadesResponse(linkProduto: true),
        6,
      ),
      (
        'só categoria liberada',
        const FuncionalidadesResponse(linkCategoria: true),
        6,
      ),
    ]) {
      testWidgets(
        'Cenário: Dado $caso, então o menu tem $quantidade itens e cada toque abre a seção certa',
        (tester) async {
          tester.view.physicalSize = const Size(390, 1200);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final repository = FuncionalidadesRepositoryFake(
            funcionalidades: liberacao,
          );
          final home = controllerDeTeste(funcionalidades: repository);
          final filiais = filiaisControllerDeTeste();
          await tester.runAsync(filiais.carregar);
          await tester.pumpWidget(
            montarTela(
              const HomeScreen(),
              home: home,
              filiais: filiais,
              funcionalidades: repository,
            ),
          );
          await tester.pumpAndSettle();

          final barra = find.byType(NavigationBar);
          expect(
            tester.widget<NavigationBar>(barra).destinations,
            hasLength(quantidade),
          );
          for (final secao in home.secoes.reversed) {
            await tester.tap(
              find.descendant(of: barra, matching: find.text(secao.titulo)),
            );
            await tester.pumpAndSettle();
            expect(home.secao, secao);
            expect(
              tester.widget<NavigationBar>(barra).selectedIndex,
              home.secoes.indexOf(secao),
            );
          }
        },
      );
    }

    testWidgets(
      'Cenário: Dado a tela larga com 6 itens, então cada toque no menu lateral abre a seção certa',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final repository = FuncionalidadesRepositoryFake(
          funcionalidades: funcionalidadesLinksFake,
        );
        final home = controllerDeTeste(funcionalidades: repository);
        final filiais = filiaisControllerDeTeste();
        await tester.runAsync(filiais.carregar);
        await tester.pumpWidget(
          montarTela(
            const HomeScreen(),
            home: home,
            filiais: filiais,
            funcionalidades: repository,
          ),
        );
        await tester.pumpAndSettle();

        final menu = find.byType(NavigationRail);
        expect(home.secoes, hasLength(6));
        for (final secao in home.secoes.reversed) {
          await tester.tap(
            find.descendant(of: menu, matching: find.text(secao.titulo)),
          );
          await tester.pumpAndSettle();
          expect(home.secao, secao);
        }
      },
    );
  });
}
