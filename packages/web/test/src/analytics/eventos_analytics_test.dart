import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tabloide_web/tabloide_web.dart';
import 'package:tabloide_core/testing.dart';

import '../../helpers/montar.dart';

const _filial = '0192f0b4-7d3f-7c21-8e4b-2d3e4f5a6b02';

const _falha = FalhaApi(codigo: 'ERRO', mensagem: 'Deu ruim.');

List<EventoAnalytics> _nomes(AnalyticsFake analytics) => [
  for (final e in analytics.eventos) e.evento,
];

List<List<Object>> _registros(AnalyticsFake analytics) => [
  for (final e in analytics.eventos) [e.evento, e.parametros],
];

void main() {
  group('Funcionalidade: eventos de analytics na web', () {
    late AnalyticsFake analytics;

    setUp(() => analytics = AnalyticsFake());

    test('Cenário: Dado credenciais aceitas, quando entro e depois saio, então registro login e logout sem dado pessoal', () async {
      final controller = loginControllerDeTeste(analytics: analytics);

      await controller.entrar(email: 'ana@bompreco.com.br', senha: 'x');
      await controller.sair();

      expect(_nomes(analytics), [
        EventoAnalytics.login,
        EventoAnalytics.logout,
      ]);
      expect(analytics.eventos.first.parametros, isEmpty);
    });

    test('Cenário: Dado credenciais recusadas, quando entro, então nenhum evento é registrado', () async {
      final controller = loginControllerDeTeste(
        analytics: analytics,
        repository: AuthRepositoryFake(falhaSimulada: _falha),
      );

      await controller.entrar(email: 'ana@bompreco.com.br', senha: 'x');

      expect(analytics.eventos, isEmpty);
    });

    test('Cenário: Dado um cadastro aceito, quando cadastro, então registro sign_up', () async {
      final controller = cadastroControllerDeTeste(analytics: analytics);

      await controller.cadastrar(
        nomeFantasia: 'Mercado Bom Preço',
        nomeResponsavel: 'Ana',
        email: 'ana@bompreco.com.br',
        senha: 'Teste1234',
        whatsapp: '11987654321',
        cnpj: '11222333000181',
        aceiteTermos: true,
      );

      expect(_nomes(analytics), [EventoAnalytics.cadastro]);
      expect(EventoAnalytics.cadastro.nome, 'sign_up');
    });

    test('Cenário: Dado uma filial nova e outra editada, quando salvo, então registro filial_salva com o modo', () async {
      final controller = filialFormControllerDeTeste(analytics: analytics);
      Future<void> salvar({String? id}) => controller.salvar(
        id: id,
        nome: 'Centro',
        cep: '13010-111',
        logradouro: 'Rua das Flores',
        numero: '120',
        complemento: '',
        bairro: 'Centro',
        cidade: 'Campinas',
        uf: 'SP',
      );

      await salvar();
      controller.reiniciar();
      await salvar(id: filialFake.id);

      expect(_registros(analytics), [
        [
          EventoAnalytics.filialSalva,
          {'modo': 'criar'},
        ],
        [
          EventoAnalytics.filialSalva,
          {'modo': 'editar'},
        ],
      ]);
    });

    test('Cenário: Dado as filiais, quando uso uma, então registro filial_selecionada', () async {
      final controller = filiaisControllerDeTeste(analytics: analytics);

      await controller.usar(filialFake);

      expect(_nomes(analytics), [EventoAnalytics.filialSelecionada]);
    });

    test('Cenário: Dado uma categoria nova, quando salvo, então registro categoria_salva no modo criar', () async {
      final controller = categoriaFormControllerDeTeste(analytics: analytics);

      await controller.salvar(filialId: _filial, nome: 'Hortifrúti');

      expect(_registros(analytics), [
        [
          EventoAnalytics.categoriaSalva,
          {'modo': 'criar'},
        ],
      ]);
    });

    test('Cenário: Dado um panfleto novo com imagem, quando salvo, então registro panfleto_salvo no modo criar', () async {
      final controller = panfletoFormControllerDeTeste(analytics: analytics);
      controller.escolherArquivo(Uint8List.fromList([1, 2, 3]), 'ok.jpg');

      await controller.salvar(filialId: _filial);

      expect(_registros(analytics), [
        [
          EventoAnalytics.panfletoSalvo,
          {'modo': 'criar'},
        ],
      ]);
    });

    test('Cenário: Dado um panfleto sem imagem, quando salvo, então nada é registrado', () async {
      final controller = panfletoFormControllerDeTeste(analytics: analytics);

      await controller.salvar(filialId: _filial);

      expect(analytics.eventos, isEmpty);
    });

    test('Cenário: Dado um produto novo, quando salvo, então registro produto_salvo no modo criar', () async {
      final controller = produtoFormControllerDeTeste(analytics: analytics);

      await controller.salvar(
        filialId: _filial,
        request: const ProdutoRequest(
          nome: 'Feijão',
          categoriaId: 'c1',
          precoPromocionalCentavos: 899,
        ),
      );

      expect(_registros(analytics), [
        [
          EventoAnalytics.produtoSalvo,
          {'modo': 'criar'},
        ],
      ]);
    });

    test('Cenário: Dado mudanças na página, quando publico com sucesso, então registro pagina_publicada', () async {
      final controller = paginaControllerDeTeste(analytics: analytics);
      await controller.carregar(filialFake.id);
      controller.moverCategoria(1, 0);

      await controller.publicar();

      expect(_nomes(analytics), [EventoAnalytics.paginaPublicada]);
    });

    test('Cenário: Dado o painel de acessos, quando troco período e filial, então registro acessos_filtro com o tipo', () async {
      final controller = acessosControllerDeTeste(analytics: analytics);

      await controller.mudarPeriodo(const PeriodoPredefinido(7));
      await controller.mudarFilial('f2');

      expect(_registros(analytics), [
        [
          EventoAnalytics.acessosFiltro,
          {'tipo': 'periodo', 'dias': 7, 'tipo_periodo': 'predefinido'},
        ],
        [
          EventoAnalytics.acessosFiltro,
          {'tipo': 'filial', 'escopo': 'uma'},
        ],
      ]);
    });

    test('Cenário: Dado o link da página, quando abro e compartilho, então registro link_aberto e link_compartilhado', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final service = LinkServiceWeb(
        analytics: analytics,
        abrirUrl: (_) async => true,
        compartilharNoSistema: (_) async => ShareResult.unavailable,
      );

      await service.abrir('https://tabloide.app/f/k7Qm2xPa');
      await service.compartilhar('Veja', 'https://tabloide.app/f/k7Qm2xPa');

      expect(_registros(analytics), [
        [EventoAnalytics.linkAberto, <String, Object>{}],
        [
          EventoAnalytics.linkCompartilhado,
          {'resultado': 'compartilhado'},
        ],
      ]);
    });

    test('Cenário: Dado o navegador sem compartilhamento, quando compartilho, então registro link_compartilhado como copiado', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final service = LinkServiceWeb(
        analytics: analytics,
        abrirUrl: (_) async => true,
        compartilharNoSistema: (_) async => throw UnsupportedError('sem'),
      );

      await service.compartilhar('Veja', 'https://tabloide.app/f/k7Qm2xPa');

      expect(_registros(analytics), [
        [
          EventoAnalytics.linkCompartilhado,
          {'resultado': 'copiado'},
        ],
      ]);
    });

    test('Cenário: Dado o launcher falhando, quando abro o link, então nada é registrado', () async {
      final service = LinkServiceWeb(
        analytics: analytics,
        abrirUrl: (_) async => false,
        compartilharNoSistema: (_) async => ShareResult.unavailable,
      );

      await service.abrir('https://tabloide.app/f/k7Qm2xPa');

      expect(analytics.eventos, isEmpty);
    });
  });

  group('Funcionalidade: telas registradas no analytics da web', () {
    testWidgets(
      'Cenário: Dado a home, quando troco de seção, então registro a tela home_<seção> uma vez',
      (tester) async {
        final analytics = AnalyticsFake();
        final filiais = filiaisControllerDeTeste();
        await tester.runAsync(filiais.carregar);
        await tester.pumpWidget(
          montarTela(
            const HomeScreen(),
            analytics: analytics,
            filiais: filiais,
          ),
        );
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pumpAndSettle();
        final barra = tester.widget<NavigationRail>(
          find.byType(NavigationRail),
        );

        barra.onDestinationSelected!(SecaoPainel.filiais.index);
        await tester.pumpAndSettle();
        barra.onDestinationSelected!(SecaoPainel.filiais.index);
        await tester.pumpAndSettle();

        expect(analytics.telas, ['home_filiais']);
      },
    );

    testWidgets(
      'Cenário: Dado o painel, então o navegador tem o observador de analytics com a raiz inicio_sessao',
      (tester) async {
        final analytics = AnalyticsFake();
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              Provider<Sessao>.value(value: sessaoDeTeste()),
              Provider<Analytics>.value(value: analytics),
              ChangeNotifierProvider(create: (_) => loginControllerDeTeste()),
              ChangeNotifierProvider(create: (_) => filiaisControllerDeTeste()),
            ],
            child: const PainelWeb(),
          ),
        );
        await tester.pumpAndSettle();

        final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(
          app.navigatorObservers,
          contains(
            isA<ObservadorAnalytics>().having(
              (o) => o.nomeDaRaiz,
              'nomeDaRaiz',
              'inicio_sessao',
            ),
          ),
        );
        expect(analytics.telas, ['inicio_sessao', 'login']);
      },
    );
  });
}
