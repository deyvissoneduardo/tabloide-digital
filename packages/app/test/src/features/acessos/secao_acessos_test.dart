import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_app/tabloide_app.dart';
import 'package:tabloide_core/testing.dart';

import '../../../helpers/montar.dart';

void main() {
  group('Funcionalidade: painel de acessos na home do app', () {
    Future<(AcessosController, AcessosRepositoryFake)> abrir(
      WidgetTester tester, {
      AcessosRepositoryFake? repository,
      List<FilialResponse>? filiais,
    }) async {
      tester.view.physicalSize = const Size(400, 3200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final acessos = repository ?? AcessosRepositoryFake();
      final listaFiliais = filiais ?? [filialFake, filialFakeBairro];
      final filiaisController = filiaisControllerDeTeste(
        repository: FilialRepositoryFake(filiais: listaFiliais),
      );
      await tester.runAsync(filiaisController.carregar);
      final controller = acessosControllerDeTeste(repository: acessos);
      await tester.pumpWidget(
        montarTela(
          Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(AppEspacamentos.md),
              children: const [SecaoAcessos()],
            ),
          ),
          filiais: filiaisController,
          acessos: controller,
        ),
      );
      final carregou = controller.filiaisMudaram([
        for (final filial in listaFiliais) filial.id,
      ]);
      await tester.pumpAndSettle();
      await carregou;
      await tester.pumpAndSettle();
      return (controller, acessos);
    }

    testWidgets(
      'Cenário: Dado o resumo demorando, quando abro, então vejo o esqueleto',
      (tester) async {
        tester.view.physicalSize = const Size(400, 3200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          montarTela(
            const Scaffold(body: SingleChildScrollView(child: SecaoAcessos())),
          ),
        );

        expect(find.byType(Esqueleto), findsNWidgets(3));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'Cenário: Dado 2 filiais e uma excluída com acessos, quando abro, então vejo total, gráfico, pico, ranking com o selo e a dica dos panfletos',
      (tester) async {
        await abrir(tester);

        expect(find.text('Acessos à sua página'), findsOneWidget);
        expect(find.text('1.925'), findsOneWidget);
        expect(find.text('Últimos 30 dias'), findsOneWidget);
        expect(find.byType(AppGraficoAcessosDia), findsOneWidget);
        expect(
          find.text('Mais movimento: sábado, entre 18h e 19h.'),
          findsOneWidget,
        );
        expect(find.text('Acessos por filial'), findsOneWidget);
        expect(find.text('Filial excluída'), findsOneWidget);
        expect(find.text('Filial'), findsOneWidget);
        expect(
          find.text(
            'Escolha uma filial no filtro acima para comparar os panfletos.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Cenário: Dado 1 filial só, quando abro, então não há ranking nem seletor de filial e os panfletos dela aparecem',
      (tester) async {
        await abrir(
          tester,
          filiais: [filialFake],
          repository: AcessosRepositoryFake(resumo: resumoAcessosPoucosFake),
        );

        expect(find.text('Acessos por filial'), findsNothing);
        expect(find.text('Filial'), findsNothing);
        expect(find.byType(AppCartaoAcessosPanfleto), findsNWidgets(2));
        expect(find.text('Melhor média'), findsOneWidget);
      },
    );

    testWidgets(
      'Cenário: Dado menos de 100 acessos, quando abro, então o pico mostra "ainda não há acessos suficientes"',
      (tester) async {
        await abrir(
          tester,
          repository: AcessosRepositoryFake(resumo: resumoAcessosPoucosFake),
        );

        expect(
          find.text(
            'Ainda não há acessos suficientes para mostrar os horários de pico '
            '(mínimo de 100 no período).',
          ),
          findsOneWidget,
        );
        expect(find.byType(AppGraficoBarras), findsNothing);
      },
    );

    testWidgets(
      'Cenário: Dado nenhum acesso no período, quando abro, então vejo o estado vazio',
      (tester) async {
        await abrir(
          tester,
          repository: AcessosRepositoryFake(resumo: resumoAcessosVazioFake),
        );

        expect(find.text('Ainda não há acessos neste período'), findsOneWidget);
        expect(find.byType(AppGraficoAcessosDia), findsNothing);
      },
    );

    testWidgets(
      'Cenário: Dado sem conexão, quando abro e toco em "Tentar de novo" com a conexão de volta, então vejo os números',
      (tester) async {
        final repository = AcessosRepositoryFake(
          falhaSimulada: const FalhaSemConexao(),
        );
        await abrir(tester, repository: repository);

        expect(find.text(const FalhaSemConexao().mensagem), findsOneWidget);

        repository.falhaSimulada = null;
        await tester.tap(find.text('Tentar de novo'));
        await tester.pumpAndSettle();

        expect(find.text('1.925'), findsOneWidget);
      },
    );

    testWidgets(
      'Cenário: Dado 2 filiais, quando escolho "Bairro Alto" no filtro, então os panfletos dela aparecem com "Melhor média"',
      (tester) async {
        final (controller, repository) = await abrir(tester);

        await tester.tap(find.text('Todas as filiais'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Bairro Alto').last);
        await tester.pumpAndSettle();

        expect(controller.filialId, filialFakeBairro.id);
        expect(repository.pedidos.last, (
          periodo: PeriodoAcessos.padrao,
          filialId: filialFakeBairro.id,
          panfletos: true,
        ));
        expect(find.byType(AppCartaoAcessosPanfleto), findsNWidgets(2));
        expect(find.text('Melhor média'), findsOneWidget);
      },
    );

    testWidgets(
      'Cenário: Dado o padrão de 30 dias, quando toco em "Hoje", então o controller pede o período de 1 dia',
      (tester) async {
        final (controller, repository) = await abrir(tester);

        await tester.tap(find.text('Hoje'));
        await tester.pumpAndSettle();

        expect(controller.periodo, const PeriodoPredefinido(1));
        expect(repository.pedidos.last.periodo, const PeriodoPredefinido(1));
        expect(find.text('Hoje'), findsNWidgets(2));
      },
    );
    group('cliques no WhatsApp (RN65)', () {
      ResumoAcessosResponse resumoCom({
        required int cliques,
        required double? taxa,
      }) => ResumoAcessosResponse(
        inicio: DateTime(2026, 11, 3),
        fim: DateTime(2026, 11, 9),
        total: 100,
        cliquesWhatsapp: cliques,
        taxaCliqueWhatsapp: taxa,
        porFilial: [
          AcessosFilialResponse(
            filialId: filialFake.id,
            nome: filialFake.nome,
            excluida: false,
            total: 100,
            cliquesWhatsapp: cliques,
          ),
        ],
        porDia: [
          AcessosDiaResponse(
            data: DateTime(2026, 11, 3),
            total: 60,
            cliquesWhatsapp: cliques,
          ),
          AcessosDiaResponse(data: DateTime(2026, 11, 4), total: 40),
        ],
        iniciosPanfleto: const [],
        pico: const PicoAcessosResponse(disponivel: false, minimo: 100),
      );

      testWidgets(
        'Cenário: Dado um resumo com 100 acessos e 5 cliques, quando abro, então vejo "5", "5,0%" e a explicação dos cliques',
        (tester) async {
          await abrir(
            tester,
            filiais: [filialFake],
            repository: AcessosRepositoryFake(
              resumo: resumoCom(cliques: 5, taxa: 5),
            ),
          );

          expect(find.text('Cliques no WhatsApp'), findsWidgets);
          expect(find.text('5'), findsOneWidget);
          expect(find.text('5,0%'), findsOneWidget);
          expect(
            find.text(
              'Cada toque no botão de WhatsApp da página conta. Um mesmo '
              'acesso pode gerar mais de um clique.',
            ),
            findsOneWidget,
          );
          expect(
            find.text('Cadastre o WhatsApp de uma filial para ver os cliques.'),
            findsNothing,
          );
        },
      );

      testWidgets(
        'Cenário: Dado taxaCliqueWhatsapp nula, quando abro, então a taxa aparece como "—"',
        (tester) async {
          await abrir(
            tester,
            filiais: [filialFake],
            repository: AcessosRepositoryFake(
              resumo: resumoCom(cliques: 5, taxa: null),
            ),
          );

          expect(find.text('—'), findsOneWidget);
        },
      );

      testWidgets(
        'Cenário: Dado nenhuma filial com WhatsApp e zero cliques, quando abro, então aparece a dica, sem indicadores nem série de cliques',
        (tester) async {
          await abrir(
            tester,
            repository: AcessosRepositoryFake(
              resumo: resumoAcessosSemCliquesFake,
            ),
          );

          expect(
            find.text('Cadastre o WhatsApp de uma filial para ver os cliques.'),
            findsOneWidget,
          );
          expect(find.text('Taxa de clique'), findsNothing);
          expect(
            tester
                .widget<AppGraficoAcessosDia>(find.byType(AppGraficoAcessosDia))
                .mostrarCliques,
            isFalse,
          );
          expect(find.textContaining('cliques no WhatsApp'), findsNothing);
        },
      );

      testWidgets(
        'Cenário: Dado uma filial com WhatsApp e zero cliques, quando abro, então os indicadores aparecem zerados',
        (tester) async {
          final (controller, _) = await abrir(
            tester,
            repository: AcessosRepositoryFake(
              resumo: resumoAcessosSemCliquesFake,
            ),
          );

          controller.whatsappDasFiliaisMudou(algumaComWhatsapp: true);
          await tester.pumpAndSettle();

          expect(find.text('Taxa de clique'), findsOneWidget);
          expect(find.text('0,0%'), findsOneWidget);
        },
      );

      testWidgets(
        'Cenário: Dado o ranking, quando abro, então cada filial mostra os seus cliques',
        (tester) async {
          await abrir(tester);

          expect(
            find.text('1.265 acessos · 80 cliques no WhatsApp'),
            findsOneWidget,
          );
          expect(
            find.text('610 acessos · 32 cliques no WhatsApp'),
            findsOneWidget,
          );
        },
      );
    });

    group('cliques nas lojas de aplicativos (RN71)', () {
      ResumoAcessosResponse resumoCom(CliquesLojasAppResponse? cliques) =>
          ResumoAcessosResponse(
            inicio: resumoAcessosFake.inicio,
            fim: resumoAcessosFake.fim,
            total: resumoAcessosFake.total,
            porFilial: resumoAcessosFake.porFilial,
            porDia: resumoAcessosFake.porDia,
            iniciosPanfleto: resumoAcessosFake.iniciosPanfleto,
            pico: resumoAcessosFake.pico,
            cliquesLojasApp: cliques,
          );

      for (final (nome, cliques, android, ios)
          in <(String, CliquesLojasAppResponse?, int?, int?)>[
            (
              'das duas lojas',
              const CliquesLojasAppResponse(android: 42, ios: 17),
              42,
              17,
            ),
            (
              'zerados só do Android',
              const CliquesLojasAppResponse(android: 0),
              0,
              null,
            ),
            ('de nenhuma loja', null, null, null),
          ]) {
        testWidgets(
          'Cenário: Dado cliques $nome, quando abro, então só há indicador das lojas enviadas',
          (tester) async {
            await abrir(
              tester,
              repository: AcessosRepositoryFake(resumo: resumoCom(cliques)),
            );

            for (final (rotulo, valor) in [
              ('Cliques no Google Play', android),
              ('Cliques na App Store', ios),
            ]) {
              final indicador = find.widgetWithText(AppIndicadorNumero, rotulo);
              if (valor == null) {
                expect(indicador, findsNothing);
              } else {
                expect(
                  tester.widget<AppIndicadorNumero>(indicador).valor,
                  valor,
                );
              }
            }
          },
        );
      }
    });
  });

  testWidgets(
    'Cenário: Dado a home, quando as filiais carregam, então o painel de acessos pede o resumo uma vez',
    (tester) async {
      final repository = AcessosRepositoryFake();
      await tester.pumpWidget(
        montarTela(
          const HomeScreen(),
          acessos: acessosControllerDeTeste(repository: repository),
        ),
      );
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pumpAndSettle();
      }

      expect(repository.pedidos, [
        (periodo: PeriodoAcessos.padrao, filialId: null, panfletos: false),
        (
          periodo: PeriodoAcessos.padrao,
          filialId: filialFake.id,
          panfletos: true,
        ),
      ]);
    },
  );

  testWidgets(
    'Cenário: Dado a home com uma filial com WhatsApp, quando as filiais carregam, então o painel passa a mostrar os cliques mesmo sem cliques no período',
    (tester) async {
      final acessos = acessosControllerDeTeste(
        repository: AcessosRepositoryFake(resumo: resumoAcessosSemCliquesFake),
      );
      final filiais = filiaisControllerDeTeste(
        repository: FilialRepositoryFake(
          filiais: [filialFakeComWhatsapp, filialFakeBairro],
        ),
      );
      await tester.runAsync(filiais.carregar);
      await tester.pumpWidget(
        montarTela(const HomeScreen(), filiais: filiais, acessos: acessos),
      );
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pumpAndSettle();
      }

      expect(acessos.mostrarCliquesWhatsapp, isTrue);
    },
  );
}
