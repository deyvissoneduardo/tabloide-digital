import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_core/tabloide_core.dart';
import 'package:tabloide_core/testing.dart';

ProdutoRequest _igualAo(ProdutoResponse produto, {bool? linkAtivo}) =>
    ProdutoRequest(
      nome: produto.nome,
      categoriaId: produto.categoria.id,
      precoPromocionalCentavos: produto.precoPromocionalCentavos,
      precoOriginalCentavos: produto.precoOriginalCentavos,
      quantidade: produto.quantidade,
      descricao: produto.descricao,
      observacao: produto.observacao,
      dataInicio: produto.vigencia.dataInicio,
      dataLimite: produto.vigencia.dataLimite,
      linkAtivo: linkAtivo,
    );

void main() {
  group('Funcionalidade: pedir o link no cadastro (RN73)', () {
    test(
      'Cenário: Dado sem escolha, quando converto, então linkAtivo não vai',
      () {
        expect(_igualAo(produtoFake).toJson(), isNot(contains('linkAtivo')));
        expect(const CategoriaRequest(nome: 'Padaria').toJson(), {
          'nome': 'Padaria',
        });
      },
    );

    test('Cenário: Dado o link ligado, quando converto, então vai true no JSON e "true" no multipart', () {
      final pedido = _igualAo(produtoFake, linkAtivo: true);

      expect(pedido.toJson()['linkAtivo'], isTrue);
      expect(pedido.toCampos()['linkAtivo'], 'true');
      expect(
        const CategoriaRequest(nome: 'Padaria', linkAtivo: true).toJson(),
        {'nome': 'Padaria', 'linkAtivo': true},
      );
    });
  });

  group('Funcionalidade: editar só o link do produto', () {
    test('Cenário: Dado só o link ligado, quando comparo, então o PATCH leva apenas linkAtivo', () {
      expect(
        EditarProdutoRequest.entre(
          produtoFake,
          _igualAo(produtoFake, linkAtivo: true),
        ).toJson(),
        {'linkAtivo': true},
      );
    });

    test('Cenário: Dado só o link desligado, quando comparo, então o PATCH leva linkAtivo false', () {
      expect(
        EditarProdutoRequest.entre(
          produtoFakeComLink,
          _igualAo(produtoFakeComLink, linkAtivo: false),
        ).toJson(),
        {'linkAtivo': false},
      );
    });

    test('Cenário: Dado um produto com link e sem escolha, quando comparo, então nada vai, nem null', () {
      expect(
        EditarProdutoRequest.entre(
          produtoFakeComLink,
          _igualAo(produtoFakeComLink),
        ).vazio,
        isTrue,
      );
    });

    test(
      'Cenário: Dado a escolha igual à atual, quando comparo, então nada vai',
      () {
        expect(
          EditarProdutoRequest.entre(
            produtoFakeComLink,
            _igualAo(produtoFakeComLink, linkAtivo: true),
          ).vazio,
          isTrue,
        );
      },
    );
  });
}
