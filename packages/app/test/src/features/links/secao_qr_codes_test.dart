import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_app/tabloide_app.dart';
import 'package:tabloide_core/testing.dart';

import '../../../helpers/montar.dart';

const _naoLiberada = FalhaApi(
  codigo: FuncionalidadesResponse.codigoNaoLiberada,
  mensagem: 'Função não liberada.',
);

void main() {
  group('Funcionalidade: página QR Codes no app', () {
    late LinkItemRepositoryFake links;
    late FuncionalidadesRepositoryFake funcionalidades;
    late FiliaisController filiais;
    late HomeController home;

    Future<void> abrir(
      WidgetTester tester, {
      LinkItemRepositoryFake? repository,
    }) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      links = repository ?? LinkItemRepositoryFake();
      funcionalidades = FuncionalidadesRepositoryFake(
        funcionalidades: funcionalidadesLinksFake,
      );
      filiais = filiaisControllerDeTeste();
      home = controllerDeTeste(funcionalidades: funcionalidades);
      await tester.runAsync(filiais.carregar);
      await tester.runAsync(home.carregarFuncionalidades);
      home.selecionar(SecaoPainel.qrCodes);
      await tester.pumpWidget(
        montarTela(
          const HomeScreen(),
          home: home,
          filiais: filiais,
          links: links,
          funcionalidades: funcionalidades,
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder chaveDe(String nome) => find.descendant(
      of: find.widgetWithText(AppLinhaQrCode, nome),
      matching: find.byType(Switch),
    );

    Finder chaveDaFilial() => find.descendant(
      of: find.byType(AppCartaoQrCodeFilial),
      matching: find.byType(Switch),
    );

    bool ligada(WidgetTester tester, Finder chave) =>
        tester.widget<Switch>(chave).value;

    Future<void> tocar(WidgetTester tester, Finder alvo) async {
      await tester.tap(alvo);
      await tester.pumpAndSettle();
    }

    testWidgets(
      'Cenário: Dado itens, então a filial vem no topo, depois categorias e produtos, sem campo de endereço',
      (tester) async {
        await abrir(tester);

        double topo(Finder f) => tester.getTopLeft(f).dy;
        expect(find.text('QR Codes · Filial Centro'), findsOneWidget);
        expect(
          topo(find.byType(AppCartaoQrCodeFilial)),
          lessThan(topo(find.text('Categorias'))),
        );
        expect(
          topo(find.text('Mercearia')),
          lessThan(topo(find.text('Arroz Tipo 1'))),
        );
        expect(find.text('Vencido · 1 acesso'), findsOneWidget);
        expect(
          find.byType(TextField),
          findsOneWidget,
          reason: 'o único campo é a busca',
        );
      },
    );

    testWidgets(
      'Cenário: Dado nenhum item, então oriento ligar no cadastro e a filial continua no topo',
      (tester) async {
        await abrir(tester, repository: LinkItemRepositoryFake(itens: []));

        expect(
          find.text('Nenhum QR Code de produto ou categoria.'),
          findsOneWidget,
        );
        expect(find.byType(AppCartaoQrCodeFilial), findsOneWidget);
      },
    );

    testWidgets(
      'Cenário: Dado uma busca sem resultado, então a filial fica no topo; ao apagar o texto, a lista volta',
      (tester) async {
        await abrir(tester);

        await tester.enterText(find.byType(TextField), 'zzz');
        await tocar(tester, find.byTooltip('Buscar'));

        expect(find.text('Nenhum QR Code com "zzz".'), findsOneWidget);
        expect(find.byType(AppCartaoQrCodeFilial), findsOneWidget);
        expect(links.chamadas.last, endsWith('1 "zzz"'));

        await tester.enterText(find.byType(TextField), '');
        await tester.pumpAndSettle();
        expect(find.byType(AppLinhaQrCode), findsNWidgets(3));
      },
    );

    testWidgets(
      'Cenário: Dado um item ligado, quando desligo, então não peço confirmação e aviso o que acontece',
      (tester) async {
        await abrir(tester);

        await tocar(tester, chaveDe('Arroz Tipo 1'));

        expect(find.byType(AlertDialog), findsNothing);
        expect(links.chamadas.last, 'item p8Rk3mXa false');
        expect(
          find.text('O QR Code agora abre a página da filial.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Cenário: Dado o QR Code da filial desligado, quando desligo um item, então aviso que a página está fora do ar',
      (tester) async {
        await abrir(
          tester,
          repository: LinkItemRepositoryFake(
            filial: qrCodeFilialFake.comAtivo(ativo: false),
          ),
        );

        await tocar(tester, chaveDe('Arroz Tipo 1'));

        expect(links.chamadas.last, 'item p8Rk3mXa false');
        expect(
          find.text('Link desligado. A página da filial está fora do ar.'),
          findsOneWidget,
        );
        expect(
          find.text('O QR Code agora abre a página da filial.'),
          findsNothing,
        );
      },
    );

    testWidgets(
      'Cenário: Dado uma categoria excluída com link, quando abro pela lista, então aviso e não ofereço a etiqueta',
      (tester) async {
        await abrir(
          tester,
          repository: LinkItemRepositoryFake(
            itens: const [
              LinkFilialItemResponse(
                codigo: 'c4Rk3mXa',
                tipo: TipoLink.categoria,
                nome: 'Mercearia',
                situacao: SituacaoLink.excluido,
                ativo: true,
                url: 'https://tabloide.app/f/k7Qm2xPa/c4Rk3mXa',
                acessos: 120,
              ),
            ],
          ),
        );

        await tocar(tester, find.text('Mercearia'));

        expect(find.byType(LinkItemScreen), findsOneWidget);
        expect(
          find.text(
            'Esta categoria foi excluída. O link mostra as ofertas da filial.',
          ),
          findsOneWidget,
        );
        expect(find.text('Baixar etiqueta'), findsNothing);
      },
    );

    for (final (situacao, aviso) in [
      (SituacaoLink.noAr, null),
      (
        SituacaoLink.semOfertas,
        'Esta categoria está sem ofertas no momento. O link mostra as outras ofertas da filial.',
      ),
    ]) {
      testWidgets(
        'Cenário: Dado uma categoria ${situacao.name}, quando abro pela lista, então a etiqueta aparece e o aviso segue a situação',
        (tester) async {
          await abrir(
            tester,
            repository: LinkItemRepositoryFake(
              itens: [
                LinkFilialItemResponse(
                  codigo: 'c4Rk3mXa',
                  tipo: TipoLink.categoria,
                  nome: 'Mercearia',
                  situacao: situacao,
                  ativo: true,
                  url: 'https://tabloide.app/f/k7Qm2xPa/c4Rk3mXa',
                  acessos: 120,
                ),
              ],
            ),
          );

          await tocar(tester, find.text('Mercearia'));

          expect(find.byType(LinkItemScreen), findsOneWidget);
          expect(find.text('Baixar etiqueta'), findsOneWidget);
          expect(
            find.textContaining('Esta categoria'),
            aviso == null ? findsNothing : findsOneWidget,
          );
          if (aviso != null) expect(find.text(aviso), findsOneWidget);
        },
      );
    }

    testWidgets(
      'Cenário: Dado um item desligado, quando ligo, então aviso que foi ativado',
      (tester) async {
        await abrir(tester);

        await tocar(tester, chaveDe('Leite 1L'));

        expect(ligada(tester, chaveDe('Leite 1L')), isTrue);
        expect(find.text('QR Code ativado.'), findsOneWidget);
      },
    );

    testWidgets(
      'Cenário: Dado a filial desligada nesta página, quando desligo um item, então o aviso usa a situação nova',
      (tester) async {
        await abrir(tester);
        await tocar(tester, chaveDaFilial());
        await tocar(tester, find.text('Tirar do ar'));

        await tocar(tester, chaveDe('Arroz Tipo 1'));

        expect(links.chamadas.last, 'item p8Rk3mXa false');
        expect(
          find.text('O QR Code agora abre a página da filial.'),
          findsNothing,
        );
        expect(
          find.text('Link desligado. A página da filial está fora do ar.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Cenário: Dado sem conexão, quando desligo um item, então a chave volta e aviso',
      (tester) async {
        await abrir(tester);
        links.falhaSimulada = const FalhaSemConexao();

        await tocar(tester, chaveDe('Mercearia'));

        expect(ligada(tester, chaveDe('Mercearia')), isTrue);
        expect(find.text(const FalhaSemConexao().mensagem), findsOneWidget);
      },
    );

    testWidgets(
      'Cenário: Dado o QR Code da filial, quando desligo e cancelo, então nada é enviado',
      (tester) async {
        await abrir(tester);

        await tocar(tester, chaveDaFilial());
        expect(find.text('Tirar a página da filial do ar?'), findsOneWidget);
        await tocar(tester, find.text('Cancelar'));

        expect(links.chamadas, hasLength(1));
        expect(ligada(tester, chaveDaFilial()), isTrue);
      },
    );

    testWidgets(
      'Cenário: Dado o QR Code da filial, quando desligo e confirmo, então o alerta aparece aqui e na lista de filiais; os itens seguem utilizáveis',
      (tester) async {
        await abrir(tester);

        await tocar(tester, chaveDaFilial());
        await tocar(tester, find.text('Tirar do ar'));

        expect(links.chamadas.last, 'filial false');
        expect(find.byType(AppAvisoFilialForaDoAr), findsOneWidget);
        expect(filiais.emUso?.qrCodeAtivo, isFalse);
        expect(
          tester.widget<Switch>(chaveDe('Mercearia')).onChanged,
          isNotNull,
        );
      },
    );

    for (final (rotulo, ativo, mensagem) in [
      ('Desativar todos', false, 'A página da filial também sai do ar.'),
      ('Ativar todos', true, 'Os que você desligou um a um também voltam.'),
    ]) {
      testWidgets(
        'Cenário: Dado "$rotulo", quando cancelo, nada sai; quando confirmo, o lote vai e a lista recarrega',
        (tester) async {
          await abrir(tester);

          await tocar(tester, find.text(rotulo));
          expect(
            find.text('$rotulo os QR Codes da filial Centro?'),
            findsOneWidget,
          );
          expect(find.text(mensagem), findsOneWidget);
          await tocar(tester, find.text('Cancelar'));
          expect(links.chamadas, hasLength(1));

          await tocar(tester, find.text(rotulo));
          await tocar(tester, find.widgetWithText(FilledButton, rotulo));

          expect(links.chamadas[1], 'todos $ativo');
          expect(links.chamadas[2], startsWith('listar'));
          expect(ligada(tester, chaveDe('Leite 1L')), ativo);
          expect(ligada(tester, chaveDaFilial()), ativo);
        },
      );
    }

    testWidgets(
      'Cenário: Dado mais itens que uma página, quando toco "Carregar mais", então o resto entra e o botão some',
      (tester) async {
        await abrir(tester, repository: LinkItemRepositoryFake(porPagina: 2));
        expect(find.byType(AppLinhaQrCode), findsNWidgets(2));

        await tocar(tester, find.text('Carregar mais'));

        expect(find.byType(AppLinhaQrCode), findsNWidgets(3));
        expect(find.text('Carregar mais'), findsNothing);
      },
    );

    testWidgets(
      'Cenário: Dado um item ligado, quando toco na linha, então abre a tela do link; desligado, não',
      (tester) async {
        await abrir(tester);

        await tocar(tester, find.text('Leite 1L'));
        expect(find.byType(LinkItemScreen), findsNothing);

        await tocar(tester, find.text('Mercearia'));
        expect(find.byType(LinkItemScreen), findsOneWidget);
      },
    );

    testWidgets(
      'Cenário: Dado a página aberta, quando a filial em uso muda, então a lista da nova filial é buscada',
      (tester) async {
        await abrir(tester);
        final outra = filialFakeBairro;
        filiais.salva(outra);

        await filiais.usar(outra);
        await tester.pumpAndSettle();

        expect(find.text('QR Codes · Filial ${outra.nome}'), findsOneWidget);
        expect(links.chamadas.last, 'listar ${outra.id} 1 ""');
      },
    );

    testWidgets(
      'Cenário: Dado a liberação retirada com a página aberta, quando mudo uma chave, então aviso, volto ao Início e a filial conta como no ar (RN82)',
      (tester) async {
        await abrir(
          tester,
          repository: LinkItemRepositoryFake(
            filial: qrCodeFilialFake.comAtivo(ativo: false),
          ),
        );
        expect(filiais.emUso?.qrCodeAtivo, isFalse);
        links.falhaSimulada = _naoLiberada;
        funcionalidades.funcionalidades = const FuncionalidadesResponse();

        await tocar(tester, chaveDe('Mercearia'));

        expect(find.text('Função não liberada.'), findsOneWidget);
        expect(home.secao, SecaoPainel.inicio);
        expect(filiais.emUso?.qrCodeAtivo, isTrue);
      },
    );
  });
}
