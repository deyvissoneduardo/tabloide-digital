import 'package:flutter/widgets.dart';
import 'package:tabloide_core/src/analytics/analytics.dart';

/// Registra `screen_view` a cada troca de página com `RouteSettings.name`.
/// Diálogos e bottom sheets (não `PageRoute`) ficam de fora. A rota raiz (`/`)
/// é registrada como [nomeDaRaiz].
class ObservadorAnalytics extends NavigatorObserver {
  ObservadorAnalytics(this._analytics, {required this.nomeDaRaiz});

  final Analytics _analytics;

  final String nomeDaRaiz;

  void _registrar(Route<dynamic>? rota) {
    if (rota is! PageRoute) return;
    final nome = rota.settings.name;
    if (nome == null) return;
    _analytics.registrarTela(
      nome == Navigator.defaultRouteName ? nomeDaRaiz : nome,
    );
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _registrar(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _registrar(newRoute);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute) _registrar(previousRoute);
  }
}
