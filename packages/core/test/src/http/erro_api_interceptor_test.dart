import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_core/src/http/dio_rest_client.dart';
import 'package:tabloide_core/src/http/erro_api_interceptor.dart';
import 'package:tabloide_core/tabloide_core.dart';
import 'package:tabloide_core/testing.dart';

final class _Adaptador implements HttpClientAdapter {
  _Adaptador({this.status = 200, this.corpo, this.erro});

  final int status;
  final Object? corpo;
  final DioException Function(RequestOptions options)? erro;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (erro case final erro?) throw erro(options);
    return ResponseBody.fromString(
      jsonEncode(corpo),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _filial = '0192f0b4-7d3f-7c21-8e4b-2d3e4f5a6b02';

void main() {
  group('Funcionalidade: erros de API enviados ao registro de erros', () {
    late RegistroErrosFake registro;

    setUp(() => registro = RegistroErrosFake());

    DioRestClient cliente(_Adaptador adaptador) => DioRestClient(
      baseUrl: 'https://api.teste/v1',
      dio: Dio(BaseOptions(baseUrl: 'https://api.teste/v1'))
        ..httpClientAdapter = adaptador
        ..interceptors.add(ErroApiInterceptor(registro)),
    );

    test('Cenário: Dado um 5xx com código, quando chamo, então registro erro de servidor com método, caminho sem ids e código, e a resposta segue para o repository', () async {
      final resposta = await cliente(
        _Adaptador(
          status: 503,
          corpo: {
            'erro': {'codigo': 'INDISPONIVEL', 'mensagem': 'Fora do ar.'},
          },
        ),
      ).post('/filiais/$_filial/produtos?busca=feijao', corpo: {'senha': 'x'});

      expect(resposta.status, 503);
      expect(registro.erros, hasLength(1));
      final erro = registro.erros.single;
      expect(erro.tipo, TipoErroApi.servidor);
      expect(erro.metodo, 'POST');
      expect(erro.caminho, '/v1/filiais/:id/produtos');
      expect(erro.status, 503);
      expect(erro.codigo, 'INDISPONIVEL');
    });

    test(
      'Cenário: Dado um 4xx de negócio, quando chamo, então nada é registrado',
      () async {
        for (final status in [400, 401, 404, 409, 422]) {
          await cliente(
            _Adaptador(
              status: status,
              corpo: {
                'erro': {'codigo': 'X', 'mensagem': 'x'},
              },
            ),
          ).get('/filiais');
        }

        expect(registro.erros, isEmpty);
      },
    );

    test(
      'Cenário: Dado sucesso, quando chamo, então nada é registrado',
      () async {
        await cliente(_Adaptador(corpo: {'ok': true})).get('/filiais');

        expect(registro.erros, isEmpty);
      },
    );

    test('Cenário: Dado falta de conexão, quando chamo, então registro sem_conexao e o repository recebe ErroSemConexao', () async {
      final chamada = cliente(
        _Adaptador(
          erro: (options) => DioException.connectionError(
            requestOptions: options,
            reason: 'sem rede',
          ),
        ),
      ).get('/filiais/123');

      await expectLater(chamada, throwsA(isA<ErroSemConexao>()));
      expect(registro.erros.single.tipo, TipoErroApi.semConexao);
      expect(registro.erros.single.caminho, '/v1/filiais/:id');
      expect(registro.erros.single.status, isNull);
    });

    test('Cenário: Dado uma falha desconhecida do Dio, quando chamo, então registro erro inesperado', () async {
      final chamada = cliente(
        _Adaptador(
          erro: (options) => DioException(
            requestOptions: options,
            error: StateError('quebrou'),
          ),
        ),
      ).delete('/categorias/9');

      await expectLater(chamada, throwsA(isA<DioException>()));
      expect(registro.erros.single.tipo, TipoErroApi.inesperado);
      expect(registro.erros.single.metodo, 'DELETE');
    });

    test('Cenário: Dado um request cancelado, quando chamo, então nada é registrado', () async {
      final chamada = cliente(
        _Adaptador(
          erro: (options) => DioException.requestCancelled(
            requestOptions: options,
            reason: 'saiu da tela',
          ),
        ),
      ).get('/filiais');

      await expectLater(chamada, throwsA(isA<DioException>()));
      expect(registro.erros, isEmpty);
    });
  });

  group('Funcionalidade: dados do erro de API sem dado pessoal', () {
    test('Cenário: Dado um erro, então os dados levam só tipo, método, caminho, status e código (String ou num)', () {
      final erro = ErroApi(
        tipo: TipoErroApi.servidor,
        metodo: 'GET',
        caminho: '/v1/cep/01001000?email=ana@x.com',
        status: 500,
        codigo: 'ERRO_INTERNO',
      );

      expect(erro.dados, {
        'tipo': 'servidor',
        'metodo': 'GET',
        'caminho': '/v1/cep/:id',
        'status': 500,
        'codigo': 'ERRO_INTERNO',
      });
      expect(erro.dados.values, everyElement(anyOf(isA<String>(), isA<num>())));
    });

    test('Cenário: Dado um erro sem status nem código, então esses campos não aparecem', () {
      final erro = ErroApi(
        tipo: TipoErroApi.semConexao,
        metodo: 'GET',
        caminho: '/v1/filiais',
      );

      expect(erro.dados.keys, ['tipo', 'metodo', 'caminho']);
    });

    test('Cenário: Dado o registro padrão (web), quando registro, então vira o evento erro_api no Analytics', () async {
      final analytics = AnalyticsFake();
      final erro = ErroApi(
        tipo: TipoErroApi.servidor,
        metodo: 'GET',
        caminho: '/v1/filiais',
        status: 502,
      );

      await RegistroErrosAnalytics(analytics).registrarErroApi(erro, null);

      expect(analytics.eventos.single.evento, EventoAnalytics.erroApi);
      expect(analytics.eventos.single.parametros, erro.dados);
    });
  });
}
