import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tabloide_core/tabloide_core.dart';

class _FirebaseAnalyticsMock extends Mock implements FirebaseAnalytics {}

void main() {
  group('Funcionalidade: envio de analytics ao Firebase', () {
    late _FirebaseAnalyticsMock firebase;
    late AnalyticsFirebase analytics;

    setUp(() {
      firebase = _FirebaseAnalyticsMock();
      analytics = AnalyticsFirebase(firebase);
    });

    test('Cenário: Dado uma tela, quando registro, então o Firebase recebe screen_view com o nome', () async {
      when(
        () => firebase.logScreenView(
          screenName: any(named: 'screenName'),
          screenClass: any(named: 'screenClass'),
        ),
      ).thenAnswer((_) async {});

      await analytics.registrarTela('perfil');

      verify(
        () =>
            firebase.logScreenView(screenName: 'perfil', screenClass: 'perfil'),
      ).called(1);
    });

    test('Cenário: Dado um evento com parâmetros, quando registro, então o Firebase recebe o nome do evento e os parâmetros', () async {
      when(
        () => firebase.logEvent(
          name: any(named: 'name'),
          parameters: any(named: 'parameters'),
        ),
      ).thenAnswer((_) async {});

      await analytics.registrarEvento(
        EventoAnalytics.produtoSalvo,
        parametros: {'modo': 'criar'},
      );
      await analytics.registrarEvento(EventoAnalytics.cadastro);

      verify(
        () => firebase.logEvent(
          name: 'produto_salvo',
          parameters: {'modo': 'criar'},
        ),
      ).called(1);
      verify(() => firebase.logEvent(name: 'sign_up')).called(1);
    });

    test('Cenário: Dado o Firebase falhando, quando registro, então a falha não chega a quem chamou', () async {
      when(
        () => firebase.logEvent(
          name: any(named: 'name'),
          parameters: any(named: 'parameters'),
        ),
      ).thenThrow(Exception('sem rede'));
      when(
        () => firebase.logScreenView(
          screenName: any(named: 'screenName'),
          screenClass: any(named: 'screenClass'),
        ),
      ).thenThrow(StateError('sem app'));

      await expectLater(
        analytics.registrarEvento(EventoAnalytics.login),
        completes,
      );
      await expectLater(analytics.registrarTela('home'), completes);
    });

    test('Cenário: Dado o Firebase não inicializado, quando registro com a instância padrão, então nada quebra', () async {
      await expectLater(
        AnalyticsFirebase().registrarEvento(EventoAnalytics.login),
        completes,
      );
    });
  });

  group('Funcionalidade: nomes dos eventos de analytics', () {
    test('Cenário: Dado os eventos, então os nomes seguem o padrão do Firebase (snake_case, até 40 caracteres)', () {
      for (final evento in EventoAnalytics.values) {
        expect(evento.nome, matches(RegExp(r'^[a-z][a-z0-9_]{0,39}$')));
      }
      expect(EventoAnalytics.cadastro.nome, 'sign_up');
      expect(EventoAnalytics.login.nome, 'login');
    });
  });
}
