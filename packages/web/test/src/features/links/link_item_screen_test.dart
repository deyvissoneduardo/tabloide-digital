import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_web/tabloide_web.dart';
import 'package:tabloide_core/testing.dart';

import '../../../helpers/montar.dart';

final _produto = ItemDoLink.produto(produtoFakeComLink, linkProdutoFake);

void main() {
  group('Funcionalidade: tela "Link e QR Code" na web', () {
    late LinkItemRepositoryFake links;
    late LinkServiceDeTeste linkService;
    late List<String> entregues;

    Future<void> abrir(
      WidgetTester tester, {
      ItemDoLink? item,
      FilialResponse? filial,
    }) async {
      tester.view.physicalSize = const Size(390, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      links = LinkItemRepositoryFake();
      linkService = LinkServiceDeTeste();
      entregues = [];
      final filiais = filiaisControllerDeTeste(
        repository: FilialRepositoryFake(filiais: [filial ?? filialFake]),
      );
      await tester.runAsync(filiais.carregar);
      await tester.pumpWidget(
        montarTela(
          LinkItemScreen(filialId: filialFake.id, item: item ?? _produto),
          filiais: filiais,
          links: links,
          linkService: linkService,
          arquivos: arquivosDeTeste(entregues),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tocar(WidgetTester tester, String texto) async {
      await tester.ensureVisible(find.text(texto));
      await tester.tap(find.text(texto));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'Cenário: Dado o link, quando abro, copio e compartilho, então abrir marca a origem do painel (RN50) e os outros usam o endereço puro',
      (tester) async {
        await abrir(tester);

        await tocar(tester, 'Abrir');
        await tocar(tester, 'Copiar link');
        await tocar(tester, 'Compartilhar link');

        expect(linkService.abertos, ['${linkProdutoFake.url}?origem=painel']);
        expect(linkService.copiados, contains(linkProdutoFake.url));
        expect(linkService.compartilhados, [
          'Confira Arroz Tipo 1 - Centro: ${linkProdutoFake.url}',
        ]);
      },
    );

    testWidgets(
      'Cenário: Dado "Incluir preço" ligado, quando baixo a etiqueta, então ela é pedida com preço e entregue',
      (tester) async {
        await abrir(tester);

        await tocar(tester, 'Incluir preço');
        await tocar(tester, 'Baixar etiqueta');
        await concluirDownload(tester);

        expect(links.chamadas.last, 'etiqueta p8Rk3mXa com preço');
        expect(entregues, ['etiqueta-arroz-tipo-1.pdf']);
      },
    );

    testWidgets(
      'Cenário: Dado falha ao baixar, então aviso e nada é entregue',
      (tester) async {
        await abrir(tester);
        links.falhaSimulada = const FalhaSemConexao();

        await tocar(tester, 'Baixar PNG');

        expect(find.text(const FalhaSemConexao().mensagem), findsOneWidget);
        expect(entregues, isEmpty);
      },
    );

    testWidgets(
      'Cenário: Dado o QR Code da filial desligado, então a tela alerta',
      (tester) async {
        await abrir(
          tester,
          filial: filialFake.comQrCodeAtivo(qrCodeAtivo: false),
        );

        expect(find.byType(AppAvisoFilialForaDoAr), findsOneWidget);
      },
    );
  });
}
