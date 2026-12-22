import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_app/tabloide_app.dart';
import 'package:tabloide_core/testing.dart';

import '../../../helpers/montar.dart';

void main() {
  late LinkItemRepositoryFake links;
  late QrCodesController controller;

  QrCodesCarregados carregados() => controller.estado as QrCodesCarregados;

  void criar([LinkItemRepositoryFake? repository]) {
    links = repository ?? LinkItemRepositoryFake();
    controller = QrCodesController(linkItemServiceDeTeste(links: links));
  }

  setUp(criar);

  group('Funcionalidade: gerenciar QR Codes no app (RN79–RN81)', () {
    test('Cenário: Dado mais de uma página, quando carrego mais, então junto as páginas até acabar', () async {
      criar(LinkItemRepositoryFake(porPagina: 2));
      await controller.abrir('f1');
      expect(carregados().itens, hasLength(2));
      expect(carregados().temMais, isTrue);

      expect(await controller.carregarMais(), isNull);

      expect(carregados().itens, linksFilialFake);
      expect(carregados().temMais, isFalse);
    });

    test('Cenário: Dado falha ao carregar mais, então mantenho a lista e devolvo a falha', () async {
      criar(LinkItemRepositoryFake(porPagina: 2));
      await controller.abrir('f1');
      links.falhaSimulada = const FalhaSemConexao();

      expect(await controller.carregarMais(), const FalhaSemConexao());

      expect(carregados().itens, hasLength(2));
      expect(controller.carregandoMais, isFalse);
    });

    test('Cenário: Dado um item, quando desligo, então só a linha dele trava até a resposta', () async {
      await controller.abrir('f1');
      final item = linksFilialFake.first;

      final pedido = controller.definirItem(item, ativo: false);
      expect(controller.alterando(item.codigo), isTrue);
      expect(controller.alterando(linksFilialFake[1].codigo), isFalse);
      expect(carregados().itens.first.ativo, isFalse);

      expect(await pedido, isNull);
      expect(controller.ocupado, isFalse);
      expect(carregados().itens.first.ativo, isFalse);
    });

    test('Cenário: Dado falha ao desligar um item, então a chave volta ao valor anterior', () async {
      await controller.abrir('f1');
      links.falhaSimulada = const FalhaSemConexao();

      final falha = await controller.definirItem(
        linksFilialFake.first,
        ativo: false,
      );

      expect(falha, const FalhaSemConexao());
      expect(carregados().itens.first.ativo, isTrue);
    });

    test('Cenário: Dado falha ao desligar a filial, então a chave volta ao valor anterior', () async {
      await controller.abrir('f1');
      links.falhaSimulada = const FalhaSemConexao();

      expect(
        await controller.definirFilial(ativo: false),
        const FalhaSemConexao(),
      );

      expect(carregados().filial.ativo, isTrue);
      expect(controller.alterandoFilial, isFalse);
    });

    test('Cenário: Dado o lote, quando desativo todos, então recarrego a lista já desligada, com a filial', () async {
      await controller.abrir('f1');

      expect(await controller.definirTodos(ativo: false), isNull);

      expect(carregados().filial.ativo, isFalse);
      expect(carregados().itens.every((item) => !item.ativo), isTrue);
      expect(links.chamadas, [
        'listar f1 1 ""',
        'todos false',
        'listar f1 1 ""',
      ]);
      expect(controller.lote, isNull);
    });

    test('Cenário: Dado uma chave em andamento, quando peço o lote, então ele não sai', () async {
      await controller.abrir('f1');
      final item = controller.definirItem(linksFilialFake.first, ativo: false);

      await controller.definirTodos(ativo: true);
      await item;

      expect(links.chamadas, isNot(contains('todos true')));
    });

    test('Cenário: Dado a troca de filial com a lista antiga em andamento, então fico com a nova', () async {
      final antiga = controller.abrir('f1');
      final nova = controller.abrir('f2');
      await Future.wait([antiga, nova]);

      expect(controller.filialId, 'f2');
      expect(controller.estado, isA<QrCodesCarregados>());
    });
  });

  group('Funcionalidade: tela do link no app', () {
    test('Cenário: Dado cada download, então a rota e o nome do arquivo são os certos', () async {
      final link = LinkItemController(linkItemServiceDeTeste(links: links));
      final item = ItemDoLink.produto(produtoFakeComLink, linkProdutoFake);
      final nomes = <String?>[];
      for (final download in DownloadLink.values) {
        final arquivo = await link.baixar('f1', item, download, comPreco: true);
        nomes.add(arquivo.fold((_) => null, (a) => a.nome));
      }

      expect(links.chamadas, [
        'qrcode p8Rk3mXa png 2048',
        'qrcode p8Rk3mXa svg 512',
        'etiqueta p8Rk3mXa com preço',
      ]);
      expect(nomes, [
        'qrcode-arroz-tipo-1.png',
        'qrcode-arroz-tipo-1.svg',
        'etiqueta-arroz-tipo-1.pdf',
      ]);
    });

    test(
      'Cenário: Dado falha no QR Code, então ele fica indisponível',
      () async {
        links.falhaSimulada = const FalhaSemConexao();
        final link = LinkItemController(linkItemServiceDeTeste(links: links));

        await link.abrir('f1', 'p8Rk3mXa');

        expect(link.qrCodeFalhou, isTrue);
        expect(link.qrCode, isNull);
      },
    );
  });
}
