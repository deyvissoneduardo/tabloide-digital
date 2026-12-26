import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tabloide_core/tabloide_core.dart';
import 'package:tabloide_core/testing.dart';

import '../../../responses/links_response_test.dart' show corpoLinks;

class _RestClientMock extends Mock implements RestClient {}

const _filial = 'f1';

const _caminho = '/painel/filiais/f1/links';

const _naoLiberada = {
  'erro': {
    'codigo': 'FUNCIONALIDADE_NAO_LIBERADA',
    'mensagem': 'Função não liberada.',
  },
};

void main() {
  late _RestClientMock client;
  late LinkItemRepositoryApi repository;
  final bytes = Uint8List.fromList([1, 2, 3]);

  setUp(() {
    client = _RestClientMock();
    repository = LinkItemRepositoryApi(client);
  });

  RestResposta resposta(int status, [Object? dados]) =>
      RestResposta(status: status, dados: dados);

  T? valorDe<T>(Either<Falha, T> r) => r.fold((_) => null, (v) => v);

  Falha falhaDe<T>(Either<Falha, T> r) => (r as Failure<Falha, T>).falha;

  group('Funcionalidade: liberação dos links na API', () {
    test('Cenário: Dado o lojista liberado, quando obtenho, então leio as duas chaves', () async {
      when(() => client.get('/painel/lojista/funcionalidades')).thenAnswer(
        (_) async =>
            resposta(200, {'linkProduto': true, 'linkCategoria': true}),
      );

      expect(
        valorDe(await FuncionalidadesRepositoryApi(client).obter()),
        funcionalidadesLinksFake,
      );
    });

    test(
      'Cenário: Dado sem conexão, quando obtenho, então recebo FalhaSemConexao',
      () async {
        when(() => client.get(any())).thenThrow(const ErroSemConexao());

        expect(
          falhaDe(await FuncionalidadesRepositoryApi(client).obter()),
          const FalhaSemConexao(),
        );
      },
    );
  });

  group('Funcionalidade: arquivos do link na API', () {
    test('Cenário: Dado o PNG de 2048 px, quando peço, então a rota leva formato e tamanho', () async {
      when(
        () => client.baixar(
          '$_caminho/p8Rk3mXa/qrcode',
          query: {'formato': 'png', 'tamanho': 2048},
        ),
      ).thenAnswer((_) async => resposta(200, bytes));

      expect(
        valorDe(await repository.qrCode(_filial, 'p8Rk3mXa', tamanho: 2048)),
        bytes,
      );
    });

    for (final (comPreco, preco) in [(true, 1), (false, 0)]) {
      test(
        'Cenário: Dado a etiqueta com preço = $comPreco, quando peço, então vai preco=$preco',
        () async {
          when(
            () => client.baixar(
              '$_caminho/p8Rk3mXa/etiqueta',
              query: {'preco': preco},
            ),
          ).thenAnswer((_) async => resposta(200, bytes));

          expect(
            valorDe(
              await repository.etiqueta(
                _filial,
                'p8Rk3mXa',
                comPreco: comPreco,
              ),
            ),
            bytes,
          );
        },
      );
    }

    test('Cenário: Dado a função não liberada (403), quando peço, então recebo o código da API', () async {
      when(() => client.baixar(any(), query: any(named: 'query')))
          .thenAnswer((_) async => resposta(403, _naoLiberada));

      expect(
        falhaDe(await repository.qrCode(_filial, 'x')),
        isA<FalhaApi>().having(
          (f) => f.codigo,
          'codigo',
          FuncionalidadesResponse.codigoNaoLiberada,
        ),
      );
    });
  });

  group('Funcionalidade: gerenciar QR Codes na API (RN79–RN81)', () {
    test('Cenário: Dado uma busca, quando listo, então vão página, tamanho e o texto sem espaços', () async {
      when(
        () => client.get(
          _caminho,
          query: {'pagina': 2, 'porPagina': 50, 'busca': 'café'},
        ),
      ).thenAnswer((_) async => resposta(200, corpoLinks()));

      final lista = valorDe(
        await repository.listar(_filial, pagina: 2, busca: ' café '),
      );

      expect(lista?.itens, [linksFilialFake.first]);
    });

    test(
      'Cenário: Dado sem busca, quando listo, então o parâmetro não vai',
      () async {
        when(() => client.get(_caminho, query: {'pagina': 1, 'porPagina': 50}))
            .thenAnswer((_) async => resposta(200, corpoLinks()));

        expect(valorDe(await repository.listar(_filial))?.total, 1);
      },
    );

    test(
      'Cenário: Dado um item, quando desligo, então o corpo leva só ativo',
      () async {
        final item = (corpoLinks()['itens']! as List).single as Map;
        when(() => client.patch('$_caminho/c4Rk3mXa', corpo: {'ativo': false}))
            .thenAnswer((_) async => resposta(200, {...item, 'ativo': false}));

        expect(
          valorDe(
            await repository.definirAtivo(_filial, 'c4Rk3mXa', ativo: false),
          ),
          linksFilialFake.first.comAtivo(ativo: false),
        );
      },
    );

    final filial = corpoLinks()['filial']!;
    for (final (forma, corpo) in [
      ('dentro de "filial"', {'filial': filial}),
      ('direto', filial),
    ]) {
      test(
        'Cenário: Dado o QR Code da filial $forma, quando ligo, então leio a filial',
        () async {
          when(() => client.patch('$_caminho/filial', corpo: {'ativo': true}))
              .thenAnswer((_) async => resposta(200, corpo));

          expect(
            valorDe(await repository.definirFilialAtiva(_filial, ativo: true)),
            qrCodeFilialFake,
          );
        },
      );
    }

    test('Cenário: Dado o lote, quando desativo todos, então o corpo leva só ativo', () async {
      when(() => client.patch(_caminho, corpo: {'ativo': false}))
          .thenAnswer((_) async => resposta(200, {'alterados': 12}));

      expect(
        (await repository.definirTodos(_filial, ativo: false)).isSuccess,
        isTrue,
      );
    });
  });
}
