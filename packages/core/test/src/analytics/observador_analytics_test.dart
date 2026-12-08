import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_core/tabloide_core.dart';
import 'package:tabloide_core/testing.dart';

class _Tela extends StatelessWidget {
  const _Tela(this.destino);

  final String? destino;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              settings: RouteSettings(name: destino),
              builder: (_) => const _Tela(null),
            ),
          ),
          child: const Text('abrir'),
        ),
        TextButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => const AlertDialog(content: Text('diálogo')),
          ),
          child: const Text('diálogo'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('voltar'),
        ),
      ],
    ),
  );
}

Future<AnalyticsFake> _montar(WidgetTester tester, {String? destino}) async {
  final analytics = AnalyticsFake();
  await tester.pumpWidget(
    MaterialApp(
      navigatorObservers: [
        ObservadorAnalytics(analytics, nomeDaRaiz: 'inicio_sessao'),
      ],
      home: _Tela(destino),
    ),
  );
  return analytics;
}

void main() {
  group('Funcionalidade: telas registradas pelo observador de analytics', () {
    testWidgets(
      'Cenário: Dado o app aberto, então a rota raiz é registrada com o nome da raiz',
      (tester) async {
        final analytics = await _montar(tester);

        expect(analytics.telas, ['inicio_sessao']);
      },
    );

    testWidgets(
      'Cenário: Dado uma rota nomeada, quando abro e volto, então registro a tela aberta e depois a anterior',
      (tester) async {
        final analytics = await _montar(tester, destino: 'perfil');

        await tester.tap(find.text('abrir'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('voltar'));
        await tester.pumpAndSettle();

        expect(analytics.telas, ['inicio_sessao', 'perfil', 'inicio_sessao']);
      },
    );

    testWidgets(
      'Cenário: Dado uma rota sem nome, quando abro, então nada novo é registrado',
      (tester) async {
        final analytics = await _montar(tester);

        await tester.tap(find.text('abrir'));
        await tester.pumpAndSettle();

        expect(analytics.telas, ['inicio_sessao']);
      },
    );

    testWidgets(
      'Cenário: Dado um diálogo, quando abro e fecho, então a tela por baixo não é registrada de novo',
      (tester) async {
        final analytics = await _montar(tester);

        await tester.tap(find.text('diálogo'));
        await tester.pumpAndSettle();
        await tester.tapAt(Offset.zero);
        await tester.pumpAndSettle();

        expect(find.text('diálogo'), findsOneWidget);
        expect(analytics.telas, ['inicio_sessao']);
      },
    );
  });
}
