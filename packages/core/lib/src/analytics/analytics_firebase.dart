import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:tabloide_core/src/analytics/analytics.dart';
import 'package:tabloide_core/src/analytics/evento_analytics.dart';

class AnalyticsFirebase implements Analytics {
  AnalyticsFirebase([this._instancia]);

  final FirebaseAnalytics? _instancia;

  @override
  Future<void> registrarTela(String nome) => _proteger(
    () => (_instancia ?? FirebaseAnalytics.instance).logScreenView(
      screenName: nome,
      screenClass: nome,
    ),
  );

  @override
  Future<void> registrarEvento(
    EventoAnalytics evento, {
    Map<String, Object> parametros = const {},
  }) => _proteger(
    () => (_instancia ?? FirebaseAnalytics.instance).logEvent(
      name: evento.nome,
      parameters: parametros.isEmpty ? null : parametros,
    ),
  );

  Future<void> _proteger(Future<void> Function() registrar) async {
    try {
      await registrar();
    } on Object catch (erro) {
      debugPrint('Analytics indisponível: $erro');
    }
  }
}
