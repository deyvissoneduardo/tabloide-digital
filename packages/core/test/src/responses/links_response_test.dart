import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_core/tabloide_core.dart';
import 'package:tabloide_core/testing.dart';

import 'categoria_response_test.dart' show corpoCategoria;
import 'filial_response_test.dart' show corpoFilial;
import 'produto_response_test.dart' show corpoProduto;

const _linkProduto = {
  'codigo': 'p8Rk3mXa',
  'url': 'https://tabloide.app/f/k7Qm2xPa/p8Rk3mXa',
  'acessos': 37,
};

const _linkCategoria = {
  'codigo': 'c4Rk3mXa',
  'url': 'https://tabloide.app/f/k7Qm2xPa/c4Rk3mXa',
  'acessos': 120,
};

Map<String, Object?> corpoLinks() => {
  'filial': {
    'nome': 'Centro',
    'url': 'https://tabloide.app/f/k7Qm2xPa',
    'ativo': true,
  },
  'itens': [
    {
      ..._linkCategoria,
      'tipo': 'CATEGORIA',
      'nome': 'Mercearia',
      'situacao': 'NO_AR',
      'ativo': true,
    },
  ],
  'total': 1,
  'pagina': 1,
  'porPagina': 50,
};

void main() {
  group('Funcionalidade: ler a liberação dos links (RN72)', () {
    test('Cenário: Dado só produto liberado, quando leio, então só ele fica ligado', () {
      final lido = FuncionalidadesResponse.fromJson(const {
        'linkProduto': true,
        'linkCategoria': false,
      });

      expect(lido, const FuncionalidadesResponse(linkProduto: true));
      expect(lido.algumLink, isTrue);
    });

    test('Cenário: Dado chaves ausentes ou que não são booleanas, quando leio, então nada fica liberado', () {
      expect(
        FuncionalidadesResponse.fromJson(const {'linkProduto': 'true'}),
        const FuncionalidadesResponse(),
      );
      expect(const FuncionalidadesResponse().algumLink, isFalse);
    });

    test('Cenário: Dado um corpo que não é objeto, quando leio, então lança FormatException', () {
      expect(
        () => FuncionalidadesResponse.fromJson(const <Object>[]),
        throwsFormatException,
      );
    });
  });

  group('Funcionalidade: ler o link do produto e da categoria (RN73)', () {
    test('Cenário: Dado a API antiga, sem o campo link, quando leio, então não há link', () {
      expect(ProdutoResponse.fromJson(corpoProduto()).link, isNull);
      expect(CategoriaResponse.fromJson(corpoCategoria()).link, isNull);
    });

    test('Cenário: Dado link null, quando leio, então não há link', () {
      expect(
        ProdutoResponse.fromJson({...corpoProduto(), 'link': null}),
        produtoFake,
      );
      expect(
        CategoriaResponse.fromJson({...corpoCategoria(), 'link': null}),
        categoriaFake,
      );
    });

    test('Cenário: Dado o link preenchido, quando leio, então ele vem com código, url e acessos e entra na igualdade', () {
      final produto = ProdutoResponse.fromJson({
        ...corpoProduto(),
        'link': _linkProduto,
      });
      final categoria = CategoriaResponse.fromJson({
        ...corpoCategoria(),
        'link': _linkCategoria,
      });

      expect(produto, produtoFakeComLink);
      expect(produto.hashCode, produtoFakeComLink.hashCode);
      expect(produto, isNot(produtoFake));
      expect(categoria, categoriaFakeComLink);
      expect(categoria.hashCode, categoriaFakeComLink.hashCode);
      expect(categoria, isNot(categoriaFake));
    });

    test(
      'Cenário: Dado um link sem url, quando leio, então lança FormatException',
      () {
        expect(
          () => ProdutoResponse.fromJson({
            ...corpoProduto(),
            'link': {'codigo': 'p8Rk3mXa', 'acessos': 1},
          }),
          throwsFormatException,
        );
      },
    );
  });

  group('Funcionalidade: ler o QR Code da filial (RN80)', () {
    test('Cenário: Dado a API antiga, sem qrCodeAtivo, quando leio, então a página conta como no ar', () {
      expect(FilialResponse.fromJson(corpoFilial()).qrCodeAtivo, isTrue);
    });

    test('Cenário: Dado qrCodeAtivo false, quando leio, então a filial está fora do ar', () {
      final filial = FilialResponse.fromJson({
        ...corpoFilial(),
        'qrCodeAtivo': false,
      });

      expect(filial.qrCodeAtivo, isFalse);
      expect(
        filial.comQrCodeAtivo(qrCodeAtivo: true),
        FilialResponse.fromJson(corpoFilial()),
        reason: 'só a chave muda',
      );
    });
  });

  group('Funcionalidade: ler a lista de QR Codes (RN79)', () {
    test('Cenário: Dado o corpo 200, quando leio, então vêm a filial, os itens e o total', () {
      final lido = LinksFilialResponse.fromJson(corpoLinks());

      expect(lido.filial, qrCodeFilialFake);
      expect(lido.itens, [linksFilialFake.first]);
      expect(lido.total, 1);
    });

    for (final (campo, valor) in [
      ('tipo', 'PANFLETO'),
      ('situacao', 'OUTRA'),
    ]) {
      test(
        'Cenário: Dado $campo desconhecido, quando leio, então lança FormatException',
        () {
          final item = (corpoLinks()['itens']! as List).single as Map;
          expect(
            () => LinkFilialItemResponse.fromJson({...item, campo: valor}),
            throwsFormatException,
          );
        },
      );
    }
  });
}
