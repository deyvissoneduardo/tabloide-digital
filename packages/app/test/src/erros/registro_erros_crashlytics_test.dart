import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tabloide_app/tabloide_app.dart';

class _CrashlyticsMock extends Mock implements FirebaseCrashlytics {}

void main() {
  group('Funcionalidade: erros de API no Crashlytics do app', () {
    late _CrashlyticsMock crashlytics;
    final erro = ErroApi(
      tipo: TipoErroApi.servidor,
      metodo: 'GET',
      caminho: '/v1/filiais/123',
      status: 503,
      codigo: 'INDISPONIVEL',
    );

    setUp(() => crashlytics = _CrashlyticsMock());

    test('Cenário: Dado um erro de API, quando registro, então vai como non-fatal com o motivo e os dados do erro', () async {
      when(
        () => crashlytics.recordError(
          any<Object>(),
          any(),
          reason: any(named: 'reason'),
          information: any(named: 'information'),
        ),
      ).thenAnswer((_) async {});
      final pilha = StackTrace.current;

      await RegistroErrosCrashlytics(crashlytics).registrarErroApi(erro, pilha);

      verify(
        () => crashlytics.recordError(
          erro,
          pilha,
          reason: 'ErroApi(servidor) GET /v1/filiais/:id 503 INDISPONIVEL',
          information: [
            'tipo: servidor',
            'metodo: GET',
            'caminho: /v1/filiais/:id',
            'status: 503',
            'codigo: INDISPONIVEL',
          ],
        ),
      ).called(1);
    });

    test('Cenário: Dado o Crashlytics falhando, quando registro, então a falha não chega à chamada da API', () async {
      when(
        () => crashlytics.recordError(
          any<Object>(),
          any(),
          reason: any(named: 'reason'),
          information: any(named: 'information'),
        ),
      ).thenThrow(StateError('sem app'));

      await expectLater(
        RegistroErrosCrashlytics(crashlytics).registrarErroApi(erro, null),
        completes,
      );
    });

    test('Cenário: Dado o Firebase não inicializado, quando registro com a instância padrão, então nada quebra', () async {
      await expectLater(
        RegistroErrosCrashlytics().registrarErroApi(erro, null),
        completes,
      );
    });
  });
}
