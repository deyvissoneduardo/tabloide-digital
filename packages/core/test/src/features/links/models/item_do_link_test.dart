import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_core/tabloide_core.dart';
import 'package:tabloide_core/testing.dart';

LinkFilialItemResponse _item(TipoLink tipo, SituacaoLink situacao) =>
    LinkFilialItemResponse(
      codigo: 'x',
      tipo: tipo,
      nome: 'Item',
      situacao: situacao,
      ativo: true,
      url: 'https://tabloide.app/f/a/x',
      acessos: 0,
    );

void main() {
  group('Funcionalidade: item da tela "Link e QR Code"', () {
    test('Cenário: Dado um produto no ar, então não há aviso e a etiqueta aceita preço', () {
      final item = ItemDoLink.produto(produtoFakeComLink, linkProdutoFake);

      expect(item.aviso, isNull);
      expect(item.podeIncluirPreco, isTrue);
      expect(item.podeBaixarEtiqueta, isTrue);
    });

    test('Cenário: Dado um produto agendado do cadastro, então o aviso traz a data', () {
      expect(
        ItemDoLink.produto(produtoFakeAgendado, linkProdutoFake).aviso,
        'Este produto entra no ar em 01/11. Até lá, o link mostra as ofertas da filial.',
      );
    });

    test('Cenário: Dado um produto vencido do cadastro, então aviso que a oferta terminou e não ofereço a etiqueta', () {
      final item = ItemDoLink.produto(produtoFakeVencido, linkProdutoFake);

      expect(item.situacao, SituacaoLink.vencido);
      expect(item.aviso, startsWith('Esta oferta terminou.'));
      expect(item.podeBaixarEtiqueta, isFalse);
    });

    test('Cenário: Dado um agendado vindo da lista, sem data, então o aviso não inventa uma', () {
      expect(
        ItemDoLink.daLista(_item(TipoLink.produto, SituacaoLink.agendado))
            .aviso,
        'Este produto ainda não entrou no ar. Até lá, o link mostra as ofertas da filial.',
      );
    });

    for (final situacao in [SituacaoLink.vencido, SituacaoLink.excluido]) {
      test(
        'Cenário: Dado um produto ${situacao.name}, então não ofereço a etiqueta',
        () {
          final item = ItemDoLink.daLista(_item(TipoLink.produto, situacao));

          expect(item.podeBaixarEtiqueta, isFalse);
          expect(item.aviso, startsWith('Esta oferta terminou.'));
        },
      );
    }

    test('Cenário: Dado uma categoria, então a etiqueta não tem preço', () {
      final item = ItemDoLink.categoria(
        categoriaFakeComLink,
        linkCategoriaFake,
      );

      expect(item.podeIncluirPreco, isFalse);
      expect(item.podeBaixarEtiqueta, isTrue);
      expect(item.aviso, isNull);
    });

    for (final (situacao, etiqueta, aviso) in [
      (SituacaoLink.noAr, true, null),
      (
        SituacaoLink.semOfertas,
        true,
        'Esta categoria está sem ofertas no momento. O link mostra as outras ofertas da filial.',
      ),
      (
        SituacaoLink.excluido,
        false,
        'Esta categoria foi excluída. O link mostra as ofertas da filial.',
      ),
    ]) {
      test(
        'Cenário: Dado uma categoria ${situacao.name} vinda da lista, então aviso e etiqueta seguem a situação',
        () {
          final item = ItemDoLink.daLista(_item(TipoLink.categoria, situacao));

          expect(item.podeBaixarEtiqueta, etiqueta);
          expect(item.aviso, aviso);
        },
      );
    }

    test('Cenário: Dado uma categoria do cadastro sem produto vigente, então aviso que está sem ofertas e mantenho a etiqueta', () {
      final item = ItemDoLink.categoria(
        CategoriaResponse(
          id: categoriaFakeComLink.id,
          nome: categoriaFakeComLink.nome,
          produtos: const ContagemProdutos(
            vigentes: 0,
            agendados: 1,
            vencidos: 2,
          ),
          podeExcluir: false,
          criadoEm: categoriaFakeComLink.criadoEm,
          atualizadoEm: categoriaFakeComLink.atualizadoEm,
          link: linkCategoriaFake,
        ),
        linkCategoriaFake,
      );

      expect(item.aviso, startsWith('Esta categoria está sem ofertas'));
      expect(item.podeBaixarEtiqueta, isTrue);
    });
  });

  group('Funcionalidade: nome do arquivo baixado', () {
    final bytes = Uint8List(0);

    for (final (nome, esperado) in [
      ('Café Torrado 500g', 'cafe-torrado-500g'),
      ('  Pão / Açúcar & Cia.  ', 'pao-acucar-cia'),
      ('🍎🍎', 'item'),
      ('a' * 120, 'a' * 60),
    ]) {
      test('Cenário: Dado "$nome", então o nome não tem acento nem espaço', () {
        expect(
          ArquivoLink.qrCode(nome, FormatoQrCode.svg, bytes).nome,
          'qrcode-$esperado.svg',
        );
        expect(
          ArquivoLink.etiqueta(nome, bytes).nome,
          'etiqueta-$esperado.pdf',
        );
      });
    }
  });
}
