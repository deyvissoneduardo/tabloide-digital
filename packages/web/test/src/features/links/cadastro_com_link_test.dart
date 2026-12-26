import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tabloide_web/tabloide_web.dart';
import 'package:tabloide_core/testing.dart';

import '../../../helpers/montar.dart';

const _naoLiberada = FalhaApi(
  codigo: FuncionalidadesResponse.codigoNaoLiberada,
  mensagem: 'Função não liberada.',
);

const _ajudasAoDesligar = [
  (
    'no ar',
    true,
    'O QR Code impresso vai abrir a página da filial. '
        'Se você ligar de novo, ele volta a funcionar.',
  ),
  (
    'desligada',
    false,
    'A página da filial está fora do ar. '
        'O QR Code impresso só volta a abrir quando o QR Code da filial for ativado.',
  ),
];

final _semAFilial = [
  (
    'fora da lista',
    () => FilialRepositoryFake(
      filiais: [filialFakeBairro.comQrCodeAtivo(qrCodeAtivo: false)],
    ),
  ),
  (
    'sem lista por falha',
    () => FilialRepositoryFake(falhaSimulada: const FalhaSemConexao()),
  ),
];

class _ProdutoRepositoryMock extends Mock implements ProdutoRepository {}

void main() {
  late ProdutoRepositoryFake produtos;
  late CategoriaRepositoryFake categorias;
  late List<Object?> resultados;
  late FiliaisController filiais;

  Future<void> abrir(
    WidgetTester tester,
    Widget tela, {
    FuncionalidadesRepositoryFake? funcionalidades,
    ProdutoRepository? produtoRepository,
    bool filialNoAr = true,
    FilialRepositoryFake? filialRepository,
  }) async {
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    produtos = ProdutoRepositoryFake(
      produtos: [produtoFake, produtoFakeAgendado],
    );
    categorias = CategoriaRepositoryFake(categorias: [categoriaFake]);
    resultados = [];
    final categoriasDaTela = categoriasControllerDeTeste(
      repository: categorias,
    );
    await tester.runAsync(() => categoriasDaTela.carregar(filialFake.id));
    filiais = filiaisControllerDeTeste(
      repository:
          filialRepository ??
          FilialRepositoryFake(
            filiais: [filialFake.comQrCodeAtivo(qrCodeAtivo: filialNoAr)],
          ),
    );
    await tester.runAsync(filiais.carregar);
    await tester.pumpWidget(
      montarTela(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => resultados.add(
              await Navigator.of(context)
                  .push<Object?>(MaterialPageRoute(builder: (_) => tela)),
            ),
            child: const Text('abrir formulário'),
          ),
        ),
        produtoRepository: produtoRepository ?? produtos,
        categoriaRepository: categorias,
        categorias: categoriasDaTela,
        filiais: filiais,
        funcionalidades:
            funcionalidades ??
            FuncionalidadesRepositoryFake(
              funcionalidades: funcionalidadesLinksFake,
            ),
      ),
    );
    await tester.tap(find.text('abrir formulário'));
    await tester.pumpAndSettle();
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    await tester.ensureVisible(find.text(texto));
    await tester.tap(find.text(texto));
    await tester.pumpAndSettle();
  }

  Finder campo(String rotulo) => find.widgetWithText(TextFormField, rotulo);

  group('Funcionalidade: link no cadastro do produto na web (RN73)', () {
    ProdutoFormScreen formulario() =>
        ProdutoFormScreen(filialId: filialFake.id, produto: produtoFake);

    for (final (caso, repository) in [
      ('sem liberação', FuncionalidadesRepositoryFake()),
      (
        'só categoria liberada',
        FuncionalidadesRepositoryFake(
          funcionalidades: const FuncionalidadesResponse(linkCategoria: true),
        ),
      ),
      (
        'falha ao buscar a liberação',
        FuncionalidadesRepositoryFake(falhaSimulada: const FalhaSemConexao()),
      ),
    ]) {
      testWidgets(
        'Cenário: Dado $caso, então não há chave e o cadastro salva normal, sem linkAtivo',
        (tester) async {
          await abrir(tester, formulario(), funcionalidades: repository);
          expect(find.byType(AppCampoLinkItem), findsNothing);

          await tester.enterText(campo('Nome do produto'), 'Arroz novo');
          await tocar(tester, 'Salvar produto');

          expect(produtos.edicoes.single.toJson(), {'nome': 'Arroz novo'});
          expect(find.byType(ProdutoFormScreen), findsNothing);
        },
      );
    }

    testWidgets(
      'Cenário: Dado a chave ligada agora, quando salvo, então a tela do link abre no lugar do formulário e quem abriu recebe o produto',
      (tester) async {
        await abrir(tester, formulario());

        await tocar(tester, 'Link e QR Code deste produto');
        await tocar(tester, 'Salvar produto');

        expect(produtos.edicoes.single.toJson(), {'linkAtivo': true});
        expect(find.byType(LinkItemScreen), findsOneWidget);
        expect(find.byType(ProdutoFormScreen), findsNothing);
        expect(
          resultados.single,
          isA<ProdutoResponse>().having((p) => p.id, 'id', produtoFake.id),
        );
      },
    );

    testWidgets(
      'Cenário: Dado um produto que já tinha link, quando mudo só o nome, então volto sem abrir a tela do link',
      (tester) async {
        await abrir(
          tester,
          ProdutoFormScreen(
            filialId: filialFake.id,
            produto: produtoFakeComLink,
          ),
        );
        produtos.produtos[0] = produtoFakeComLink;

        await tester.enterText(campo('Nome do produto'), 'Arroz novo');
        await tocar(tester, 'Salvar produto');

        expect(produtos.edicoes.single.toJson(), {'nome': 'Arroz novo'});
        expect(find.byType(LinkItemScreen), findsNothing);
        expect(resultados, hasLength(1));
      },
    );

    testWidgets(
      'Cenário: Dado o link salvo e a foto falhando, quando desligo a chave e salvo de novo, então o desligamento é enviado',
      (tester) async {
        final repository = _ProdutoRepositoryMock();
        registerFallbackValue(
          EditarProdutoRequest.entre(
            produtoFake,
            ProdutoRequest(
              nome: produtoFake.nome,
              categoriaId: produtoFake.categoria.id,
              precoPromocionalCentavos: produtoFake.precoPromocionalCentavos,
            ),
          ),
        );
        when(() => repository.editar(any(), any(), any()))
            .thenAnswer((_) async => Success(produtoFakeComLink));
        when(() => repository.removerFoto(any(), any()))
            .thenAnswer((_) async => const Failure(FalhaSemConexao()));
        List<Object?> enviados() => [
          for (final pedido in verify(
            () => repository.editar(any(), any(), captureAny()),
          ).captured)
            (pedido as EditarProdutoRequest).toJson(),
        ];
        await abrir(tester, formulario(), produtoRepository: repository);
        await tocar(tester, 'Remover imagem');
        await tocar(tester, 'Link e QR Code deste produto');
        await tocar(tester, 'Salvar produto');
        expect(enviados(), [
          {'linkAtivo': true},
        ]);
        expect(find.byType(ProdutoFormScreen), findsOneWidget);

        await tocar(tester, 'Link e QR Code deste produto');
        await tocar(tester, 'Salvar produto');

        expect(enviados(), [
          {'linkAtivo': false},
        ]);
      },
    );

    testWidgets(
      'Cenário: Dado o 403 da função, quando salvo, então aviso, escondo a chave, mantenho o texto e o próximo salvar vai sem linkAtivo',
      (tester) async {
        await abrir(tester, formulario());
        await tester.enterText(campo('Nome do produto'), 'Arroz novo');
        await tocar(tester, 'Link e QR Code deste produto');
        produtos.falhaSimulada = _naoLiberada;

        await tocar(tester, 'Salvar produto');

        expect(find.text('Função não liberada.'), findsOneWidget);
        expect(find.byType(AppCampoLinkItem), findsNothing);
        expect(find.text('Arroz novo'), findsOneWidget);

        produtos.falhaSimulada = null;
        await tocar(tester, 'Salvar produto');

        expect(produtos.edicoes.last.toJson(), {'nome': 'Arroz novo'});
        expect(find.byType(LinkItemScreen), findsNothing);
      },
    );

    for (final (caso, filialNoAr, ajuda) in _ajudasAoDesligar) {
      testWidgets(
        'Cenário: Dado um produto com link e a filial $caso, quando desligo a chave, então a ajuda diz o que o QR Code impresso faz',
        (tester) async {
          await abrir(
            tester,
            ProdutoFormScreen(
              filialId: filialFake.id,
              produto: produtoFakeComLink,
            ),
            filialNoAr: filialNoAr,
          );

          await tocar(tester, 'Link e QR Code deste produto');

          expect(find.text(ajuda), findsOneWidget);
        },
      );
    }

    for (final (caso, repository) in _semAFilial) {
      testWidgets(
        'Cenário: Dado um produto com link e a filial $caso, quando desligo a chave, então conta como no ar',
        (tester) async {
          await abrir(
            tester,
            ProdutoFormScreen(
              filialId: filialFake.id,
              produto: produtoFakeComLink,
            ),
            filialRepository: repository(),
          );

          await tocar(tester, 'Link e QR Code deste produto');

          expect(find.text(_ajudasAoDesligar.first.$3), findsOneWidget);
          expect(find.text(_ajudasAoDesligar.last.$3), findsNothing);
        },
      );
    }

    testWidgets(
      'Cenário: Dado um produto com a chave desligada, quando a filial sai do ar e volta, então a ajuda acompanha',
      (tester) async {
        await abrir(
          tester,
          ProdutoFormScreen(
            filialId: filialFake.id,
            produto: produtoFakeComLink,
          ),
        );
        await tocar(tester, 'Link e QR Code deste produto');

        for (final (_, noAr, ajuda) in _ajudasAoDesligar.reversed) {
          filiais.salva(filialFake.comQrCodeAtivo(qrCodeAtivo: noAr));
          await tester.pumpAndSettle();

          expect(find.text(ajuda), findsOneWidget);
        }
      },
    );
  });

  group('Funcionalidade: link no cadastro da categoria na web (RN73)', () {
    CategoriaFormScreen formulario([CategoriaResponse? categoria]) =>
        CategoriaFormScreen(filialId: filialFake.id, categoria: categoria);

    testWidgets(
      'Cenário: Dado só produto liberado, então a categoria continua "Renomear", sem chave',
      (tester) async {
        await abrir(
          tester,
          formulario(categoriaFake),
          funcionalidades: FuncionalidadesRepositoryFake(
            funcionalidades: const FuncionalidadesResponse(linkProduto: true),
          ),
        );

        expect(find.text('Renomear categoria'), findsOneWidget);
        expect(find.byType(AppCampoLinkItem), findsNothing);
      },
    );

    testWidgets(
      'Cenário: Dado o mesmo nome e a chave ligada, quando salvo, então envio o link e a tela dele abre',
      (tester) async {
        await abrir(tester, formulario(categoriaFake));
        expect(find.text('Editar categoria'), findsOneWidget);

        await tocar(tester, 'Link e QR Code desta categoria');
        await tocar(tester, 'Salvar categoria');

        expect(
          categorias.pedidos.single,
          CategoriaRequest(nome: categoriaFake.nome, linkAtivo: true),
        );
        expect(find.byType(LinkItemScreen), findsOneWidget);
        expect(find.text('Incluir preço'), findsNothing);
      },
    );

    testWidgets(
      'Cenário: Dado uma categoria nova com a chave desligada, quando salvo, então linkAtivo não vai e volto',
      (tester) async {
        await abrir(tester, formulario());

        await tester.enterText(campo('Nome da categoria'), 'Padaria');
        await tocar(tester, 'Salvar categoria');

        expect(
          categorias.pedidos.single,
          const CategoriaRequest(nome: 'Padaria'),
        );
        expect(find.byType(LinkItemScreen), findsNothing);
        expect(find.byType(CategoriaFormScreen), findsNothing);
      },
    );

    testWidgets(
      'Cenário: Dado o 403 da função, quando salvo, então escondo a chave e mantenho o nome',
      (tester) async {
        await abrir(tester, formulario());
        await tester.enterText(campo('Nome da categoria'), 'Padaria');
        await tocar(tester, 'Link e QR Code desta categoria');
        categorias.falhaSimulada = _naoLiberada;

        await tocar(tester, 'Salvar categoria');

        expect(find.byType(AppCampoLinkItem), findsNothing);
        expect(find.text('Padaria'), findsOneWidget);
      },
    );

    for (final (caso, filialNoAr, ajuda) in _ajudasAoDesligar) {
      testWidgets(
        'Cenário: Dado uma categoria com link e a filial $caso, quando desligo a chave, então a ajuda diz o que o QR Code impresso faz',
        (tester) async {
          await abrir(
            tester,
            formulario(categoriaFakeComLink),
            filialNoAr: filialNoAr,
          );

          await tocar(tester, 'Link e QR Code desta categoria');

          expect(find.text(ajuda), findsOneWidget);
        },
      );
    }

    for (final (caso, repository) in _semAFilial) {
      testWidgets(
        'Cenário: Dado uma categoria com link e a filial $caso, quando desligo a chave, então conta como no ar',
        (tester) async {
          await abrir(
            tester,
            formulario(categoriaFakeComLink),
            filialRepository: repository(),
          );

          await tocar(tester, 'Link e QR Code desta categoria');

          expect(find.text(_ajudasAoDesligar.first.$3), findsOneWidget);
          expect(find.text(_ajudasAoDesligar.last.$3), findsNothing);
        },
      );
    }

    testWidgets(
      'Cenário: Dado uma categoria com a chave desligada, quando a filial sai do ar e volta, então a ajuda acompanha',
      (tester) async {
        await abrir(tester, formulario(categoriaFakeComLink));
        await tocar(tester, 'Link e QR Code desta categoria');

        for (final (_, noAr, ajuda) in _ajudasAoDesligar.reversed) {
          filiais.salva(filialFake.comQrCodeAtivo(qrCodeAtivo: noAr));
          await tester.pumpAndSettle();

          expect(find.text(ajuda), findsOneWidget);
        }
      },
    );
  });
}
