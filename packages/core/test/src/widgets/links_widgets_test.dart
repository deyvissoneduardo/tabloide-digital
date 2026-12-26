import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_core/tabloide_core.dart';
import 'package:tabloide_core/testing.dart';

import '../../helpers/montar.dart';

LinkItemResponse _link(int acessos) => LinkItemResponse(
  codigo: 'p8Rk3mXa',
  url: 'https://tabloide.app/f/k7Qm2xPa/p8Rk3mXa',
  acessos: acessos,
);

Widget _painel({
  ItemDoLink? item,
  bool filialNoAr = true,
  bool contaAtiva = true,
  DownloadLink? baixando,
  ValueChanged<DownloadLink>? aoBaixar,
}) => montarComMarca(
  AppPainelLinkItem(
    item: item ?? ItemDoLink.produto(produtoFake, _link(37)),
    nomeFilial: 'Centro',
    qrCode: pngQrCodeFake,
    filialNoAr: filialNoAr,
    contaAtiva: contaAtiva,
    incluirPreco: false,
    baixando: baixando,
    aoMudarPreco: (_) {},
    aoAbrir: () {},
    aoCopiar: () {},
    aoCompartilhar: () {},
    aoBaixar: aoBaixar ?? (_) {},
  ),
);

void main() {
  group('Funcionalidade: painel do link', () {
    for (final (acessos, texto) in [
      (0, 'Aberto 0 vezes'),
      (1, 'Aberto 1 vez'),
      (1234, 'Aberto 1.234 vezes'),
    ]) {
      testWidgets('Cenário: Dado $acessos acessos, então "$texto"', (
        tester,
      ) async {
        await tester.pumpWidget(
          _painel(item: ItemDoLink.produto(produtoFake, _link(acessos))),
        );

        expect(find.text('Filial Centro · $texto'), findsOneWidget);
      });
    }

    testWidgets(
      'Cenário: Dado um produto, então posso incluir preço; dado uma categoria, não',
      (tester) async {
        await tester.pumpWidget(_painel());
        expect(find.text('Incluir preço'), findsOneWidget);

        await tester.pumpWidget(
          _painel(
            item: ItemDoLink.categoria(categoriaFakeComLink, linkCategoriaFake),
          ),
        );
        expect(find.text('Incluir preço'), findsNothing);
        expect(find.text('Baixar etiqueta'), findsOneWidget);
      },
    );

    testWidgets(
      'Cenário: Dado conta inativa e filial desligada, então os dois alertas aparecem',
      (tester) async {
        await tester.pumpWidget(_painel(contaAtiva: false, filialNoAr: false));

        expect(
          find.text('Sua página está fora do ar até a conta ser ativada.'),
          findsOneWidget,
        );
        expect(find.byType(AppAvisoFilialForaDoAr), findsOneWidget);
      },
    );

    testWidgets(
      'Cenário: Dado um produto vencido, então a etiqueta some e o aviso explica',
      (tester) async {
        await tester.pumpWidget(
          _painel(item: ItemDoLink.daLista(linksFilialFake.last)),
        );

        expect(find.text('Baixar etiqueta'), findsNothing);
        expect(
          find.text(
            'Esta oferta terminou. O link mostra as ofertas da filial.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Cenário: Dado um download em andamento, então os outros ficam travados',
      (tester) async {
        final baixados = <DownloadLink>[];
        await tester.pumpWidget(
          _painel(baixando: DownloadLink.png, aoBaixar: baixados.add),
        );

        await tester.ensureVisible(find.text('Baixar SVG'));
        await tester.tap(find.text('Baixar SVG'));

        expect(baixados, isEmpty);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );
  });

  group('Funcionalidade: chave do link no cadastro', () {
    for (final (tipo, titulo, ajuda) in [
      (
        TipoLink.produto,
        'Link e QR Code deste produto',
        'Quando a oferta terminar, o QR Code mostra as ofertas da filial. '
            'Para um QR Code permanente, use o da categoria.',
      ),
      (
        TipoLink.categoria,
        'Link e QR Code desta categoria',
        'Mostra sempre os produtos vigentes desta categoria.',
      ),
    ]) {
      testWidgets(
        'Cenário: Dado ${tipo.name}, então título e ajuda são dele; ao desligar um link salvo, a ajuda avisa do impresso',
        (tester) async {
          Widget campo({
            required bool valor,
            required bool salvo,
            bool filialNoAr = true,
          }) => montarComMarca(
            AppCampoLinkItem(
              tipo: tipo,
              valor: valor,
              jaTinhaLink: salvo,
              filialNoAr: filialNoAr,
              aoMudar: (_) {},
            ),
          );
          await tester.pumpWidget(campo(valor: false, salvo: false));
          expect(find.text(titulo), findsOneWidget);
          expect(find.text(ajuda), findsOneWidget);

          await tester.pumpWidget(campo(valor: false, salvo: true));
          expect(
            find.text(
              'O QR Code impresso vai abrir a página da filial. '
              'Se você ligar de novo, ele volta a funcionar.',
            ),
            findsOneWidget,
          );

          await tester.pumpWidget(
            campo(valor: false, salvo: true, filialNoAr: false),
          );
          expect(
            find.text(
              'A página da filial está fora do ar. '
              'O QR Code impresso só volta a abrir quando o QR Code da filial for ativado.',
            ),
            findsOneWidget,
          );

          for (final (valor, salvo) in [(false, false), (true, true)]) {
            await tester.pumpWidget(
              campo(valor: valor, salvo: salvo, filialNoAr: false),
            );
            expect(find.text(ajuda), findsOneWidget);
          }
        },
      );
    }
  });

  group('Funcionalidade: linha e cartão da página QR Codes', () {
    testWidgets(
      'Cenário: Dado um item vencido com 1 acesso, então mostro a situação e o singular, sem campo de endereço',
      (tester) async {
        await tester.pumpWidget(
          montarComMarca(
            AppLinhaQrCode(item: linksFilialFake.last, aoMudar: (_) {}),
          ),
        );

        expect(find.text('Vencido · 1 acesso'), findsOneWidget);
        expect(find.textContaining('https://'), findsNothing);
      },
    );

    testWidgets(
      'Cenário: Dado a filial desligada, então o cartão mostra o alerta; travado, a chave não responde',
      (tester) async {
        await tester.pumpWidget(
          montarComMarca(
            const AppCartaoQrCodeFilial(ativo: false, aoMudar: null),
          ),
        );

        expect(find.byType(AppAvisoFilialForaDoAr), findsOneWidget);
        expect(
          tester.widget<SwitchListTile>(find.byType(SwitchListTile)).onChanged,
          isNull,
        );
      },
    );
  });

  group('Funcionalidade: ação "Link e QR Code" nos cartões', () {
    Future<void> abrirMenu(WidgetTester tester, Widget cartao) async {
      await tester.pumpWidget(montarComMarca(cartao));
      await tester.tap(find.byIcon(Icons.adaptive.more));
      await tester.pumpAndSettle();
    }

    for (final (produto, acha) in [
      (produtoFake, findsNothing),
      (produtoFakeComLink, findsOneWidget),
    ]) {
      testWidgets(
        'Cenário: Dado produto com link = ${produto.link != null}, então a ação segue o link',
        (tester) async {
          await abrirMenu(
            tester,
            AppCartaoProduto(produto: produto, aoEscolherAcao: (_) {}),
          );

          expect(find.text('Link e QR Code'), acha);
        },
      );
    }

    testWidgets(
      'Cenário: Dado a categoria com link e a função liberada, então o menu diz "Editar" e traz a ação',
      (tester) async {
        final acoes = <AcaoCategoria>[];
        await abrirMenu(
          tester,
          AppCartaoCategoria(
            categoria: categoriaFakeComLink,
            linkLiberado: true,
            aoEscolherAcao: acoes.add,
          ),
        );

        expect(find.text('Editar'), findsOneWidget);
        expect(find.text('Renomear'), findsNothing);
        await tester.tap(find.text('Link e QR Code'));
        await tester.pumpAndSettle();
        expect(acoes, [AcaoCategoria.link]);
      },
    );
  });
}
