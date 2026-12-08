import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_web/tabloide_web.dart';
import 'package:tabloide_core/testing.dart';

void main() {
  group('Funcionalidade: estado do login na web', () {
    test(
      'Cenário: Dado o controller recém-criado, então está ocioso e sem sessão',
      () {
        final controller = LoginController(
          AuthServiceWeb(AuthRepositoryFake(), sessaoDeTeste()),
          AnalyticsFake(),
        );

        expect(controller.estado, isA<LoginOcioso>());
        expect(controller.sessao, isNull);
      },
    );

    test('Cenário: Dado credenciais aceitas, quando entro, então passo por enviando e guardo a sessão em memória', () async {
      final repository = AuthRepositoryFake();
      final controller = LoginController(
        AuthServiceWeb(repository, sessaoDeTeste()),
        AnalyticsFake(),
      );
      final estados = <LoginEstado>[];
      controller.addListener(() => estados.add(controller.estado));

      await controller.entrar(
        email: '  ana@bompreco.com.br ',
        senha: ' Teste1234 ',
      );

      expect(estados, [isA<LoginEnviando>(), isA<LoginConcluido>()]);
      expect(controller.sessao, sessaoFake);
      expect(repository.pedidos, [
        const LoginRequest(email: 'ana@bompreco.com.br', senha: 'Teste1234'),
      ], reason: 'e-mail e senha vão sem espaços nas pontas');
    });

    test('Cenário: Dado credenciais recusadas, quando entro, então fico com a falha e sem sessão', () async {
      const falha = FalhaApi(
        codigo: 'CREDENCIAIS_INVALIDAS',
        mensagem: 'E-mail ou senha incorretos.',
      );
      final controller = LoginController(
        AuthServiceWeb(
          AuthRepositoryFake(falhaSimulada: falha),
          sessaoDeTeste(),
        ),
        AnalyticsFake(),
      );

      await controller.entrar(email: 'a@b.com', senha: 'errada');

      expect(
        controller.estado,
        isA<LoginComFalha>().having((e) => e.falha, 'falha', falha),
      );
      expect(controller.sessao, isNull);
    });

    test('Cenário: Dado um login em andamento, quando peço de novo, então não envio duas vezes', () async {
      final repository = AuthRepositoryFake();
      final controller = LoginController(
        AuthServiceWeb(repository, sessaoDeTeste()),
        AnalyticsFake(),
      );

      await Future.wait([
        controller.entrar(email: 'a@b.com', senha: 'x'),
        controller.entrar(email: 'a@b.com', senha: 'x'),
      ]);

      expect(repository.pedidos, hasLength(1));
    });
  });
}
