import 'package:tabloide_core/src/analytics/analytics.dart';
import 'package:tabloide_core/src/analytics/evento_analytics.dart';
import 'package:tabloide_core/src/erros/erro_api.dart';
import 'package:tabloide_core/src/erros/registro_erros.dart';

/// Registro padrão, usado na web (o Crashlytics não tem suporte a web):
/// cada erro vira o evento `erro_api` no Firebase Analytics.
class RegistroErrosAnalytics implements RegistroErros {
  RegistroErrosAnalytics(this._analytics);

  final Analytics _analytics;

  @override
  Future<void> registrarErroApi(ErroApi erro, StackTrace? pilha) => _analytics
      .registrarEvento(EventoAnalytics.erroApi, parametros: erro.dados);
}
