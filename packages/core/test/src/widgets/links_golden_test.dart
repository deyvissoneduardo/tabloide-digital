import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:tabloide_core/tabloide_core.dart';
import 'package:tabloide_core/testing.dart';

import '../../helpers/montar.dart';

GoldenTestScenario _cenario(String nome, Widget filho, {double altura = 220}) =>
    GoldenTestScenario(
      name: nome,
      constraints: BoxConstraints.tightFor(width: 390, height: altura),
      child: montarComMarca(filho),
    );

void main() {
  goldenTest(
    'Cenário: Dado os componentes de link, então chave, cartão da filial, linha e QR Code seguem o tema',
    fileName: 'links_componentes',
    pumpBeforeTest: precacheImages,
    builder: () => GoldenTestGroup(
      columns: 3,
      children: [
        for (final (nome, tipo, valor, salvo) in [
          ('Chave de produto', TipoLink.produto, true, false),
          ('Chave de categoria', TipoLink.categoria, false, false),
          ('Chave ao desligar', TipoLink.produto, false, true),
        ])
          _cenario(
            nome,
            AppCampoLinkItem(
              tipo: tipo,
              valor: valor,
              jaTinhaLink: salvo,
              aoMudar: (_) {},
            ),
          ),
        for (final ativo in [true, false])
          _cenario(
            'Filial ${ativo ? 'ligada' : 'desligada'}',
            AppCartaoQrCodeFilial(ativo: ativo, aoMudar: (_) {}),
          ),
        _cenario(
          'Linhas',
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppLinhaQrCode(item: linksFilialFake.first, aoMudar: (_) {}),
              AppLinhaQrCode(item: linksFilialFake.last, aoMudar: null),
            ],
          ),
        ),
        for (final (nome, carregado, falhou) in [
          ('QR Code pronto', true, false),
          ('QR Code carregando', false, false),
          ('QR Code com falha', false, true),
        ])
          _cenario(
            nome,
            AppImagemQrCode(
              qrCode: carregado ? pngQrCodeFake : null,
              falhou: falhou,
              descricao: 'QR Code de teste',
            ),
          ),
      ],
    ),
  );

  goldenTest(
    'Cenário: Dado o painel do link com alertas, então conta inativa, filial fora do ar e oferta vencida aparecem',
    fileName: 'links_painel_alertas',
    pumpBeforeTest: precacheImages,
    builder: () => GoldenTestGroup(
      children: [
        _cenario(
          'Produto vencido',
          AppPainelLinkItem(
            item: ItemDoLink.daLista(linksFilialFake.last),
            nomeFilial: 'Centro',
            qrCode: pngQrCodeFake,
            contaAtiva: false,
            filialNoAr: false,
            incluirPreco: false,
            aoMudarPreco: (_) {},
            aoAbrir: () {},
            aoCopiar: () {},
            aoCompartilhar: () {},
            aoBaixar: (_) {},
          ),
          altura: 844,
        ),
      ],
    ),
  );

  goldenTest(
    'Cenário: Dado o menu com 6 itens, então os rótulos aparecem onde cabem e só os ícones no estreito',
    fileName: 'barra_secoes',
    builder: () => GoldenTestGroup(
      children: [
        for (final largura in const [390.0, 320.0])
          GoldenTestScenario(
            name: '${largura.toInt()} px',
            constraints: BoxConstraints.tightFor(width: largura, height: 120),
            child: montarComMarca(
              AppBarraSecoes(
                secoes: SecaoPainel.values,
                secao: SecaoPainel.inicio,
                aoSelecionar: (_) {},
              ),
            ),
          ),
      ],
    ),
  );
}
