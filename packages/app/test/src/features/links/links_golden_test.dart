import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_app/tabloide_app.dart';
import 'package:tabloide_core/testing.dart';

import '../../../helpers/montar.dart';

const _tamanho = Size(390, 844);

Future<void> _assentar(WidgetTester tester) async {
  await precarregarLogo(tester);
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
  }
  await tester.runAsync(
    () => Future.wait([
      for (final elemento in find.byType(Image).evaluate())
        if ((elemento.widget as Image).image case final MemoryImage qrCode)
          precacheImage(qrCode, elemento),
    ]),
  );
  await tester.pumpAndSettle();
}

FuncionalidadesRepositoryFake _liberadas() =>
    FuncionalidadesRepositoryFake(funcionalidades: funcionalidadesLinksFake);

FiliaisController _filiais() => filiaisControllerDeTeste()..carregar();

GoldenTestScenario _cenario(
  String nome,
  Widget tela, {
  Size tamanho = _tamanho,
  double escala = 1,
  LinkItemRepository? links,
}) => GoldenTestScenario(
  name: nome,
  constraints: BoxConstraints.tight(tamanho),
  child: MediaQuery(
    data: MediaQueryData(size: tamanho, textScaler: TextScaler.linear(escala)),
    child: montarTela(
      tela,
      filiais: _filiais(),
      funcionalidades: _liberadas(),
      links: links,
    ),
  ),
);

void main() {
  goldenTest(
    'Cenário: Dado a página QR Codes no app, então ela mostra ligada, com a filial desligada e vazia',
    fileName: 'qr_codes_app',
    pumpBeforeTest: _assentar,
    builder: () => GoldenTestGroup(
      columns: 3,
      children: [
        for (final (nome, links) in [
          ('Ligada', LinkItemRepositoryFake()),
          (
            'Filial desligada',
            LinkItemRepositoryFake(
              filial: qrCodeFilialFake.comAtivo(ativo: false),
            ),
          ),
          ('Vazia', LinkItemRepositoryFake(itens: [])),
        ])
          _cenario(nome, const Scaffold(body: SecaoQrCodes()), links: links),
      ],
    ),
  );

  goldenTest(
    'Cenário: Dado a tela do link no app, então produto oferece preço na etiqueta e categoria não',
    fileName: 'link_item_app',
    pumpBeforeTest: _assentar,
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        for (final (nome, item) in [
          ('Produto', ItemDoLink.produto(produtoFakeComLink, linkProdutoFake)),
          (
            'Categoria',
            ItemDoLink.categoria(categoriaFakeComLink, linkCategoriaFake),
          ),
        ])
          _cenario(
            nome,
            LinkItemScreen(filialId: filialFake.id, item: item),
            tamanho: Size(_tamanho.width, 1000),
          ),
      ],
    ),
  );

  goldenTest(
    'Cenário: Dado os formulários com o link liberado no app, então a chave aparece',
    fileName: 'cadastro_com_link_app',
    pumpBeforeTest: _assentar,
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        _cenario(
          'Produto',
          ProdutoFormScreen(
            filialId: filialFake.id,
            produto: produtoFakeComLink,
          ),
          tamanho: Size(_tamanho.width, 1400),
        ),
        _cenario(
          'Categoria',
          CategoriaFormScreen(
            filialId: filialFake.id,
            categoria: categoriaFakeComLink,
          ),
        ),
      ],
    ),
  );

  goldenTest(
    'Cenário: Dado 6 itens no menu do app, então ele aparece no celular comum, no estreito e com fonte ampliada',
    fileName: 'menu_6_itens_app',
    pumpBeforeTest: _assentar,
    builder: () => GoldenTestGroup(
      columns: 3,
      children: [
        for (final (largura, escala) in const [
          (390.0, 1.0),
          (320.0, 1.0),
          (320.0, 1.3),
        ])
          _cenario(
            '${largura.toInt()} px, fonte $escala',
            const HomeScreen(),
            tamanho: Size(largura, 640),
            escala: escala,
          ),
      ],
    ),
  );
}
