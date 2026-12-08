import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tabloide_app/tabloide_app.dart';
import 'package:tabloide_core/testing.dart';

import '../helpers/montar.dart';

void main() {
  group('Funcionalidade: raiz do painel mobile', () {
    testWidgets(
      'Cenário: Dado o painel, quando o app abre, então título e tema (só claro) são do Tabloide Digital e sem sessão no cache o login aparece',
      (tester) async {
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              Provider<Sessao>.value(value: sessaoDeTeste()),
              Provider<Analytics>.value(value: AnalyticsFake()),
              ChangeNotifierProvider(create: (_) => loginControllerDeTeste()),
              ChangeNotifierProvider(create: (_) => filiaisControllerDeTeste()),
            ],
            child: const PainelApp(),
          ),
        );
        await tester.pumpAndSettle();

        final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(app.title, 'Tabloide Digital');
        expect(app.theme?.colorScheme.primary, AppCores.primaria);
        expect(app.darkTheme, isNull);
        expect(app.themeMode, ThemeMode.light);
        expect(app.locale, const Locale('pt', 'BR'));
        expect(
          Localizations.localeOf(tester.element(find.byType(Scaffold).first)),
          const Locale('pt', 'BR'),
        );
        expect(find.byType(LoginScreen), findsOneWidget);
      },
    );
  });
}
