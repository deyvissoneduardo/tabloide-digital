import 'package:tabloide_core/src/analytics/analytics.dart';
import 'package:tabloide_core/src/analytics/evento_analytics.dart';

typedef EventoRegistrado = ({
  EventoAnalytics evento,
  Map<String, Object> parametros,
});

class AnalyticsFake implements Analytics {
  final telas = <String>[];

  final eventos = <EventoRegistrado>[];

  @override
  Future<void> registrarTela(String nome) async => telas.add(nome);

  @override
  Future<void> registrarEvento(
    EventoAnalytics evento, {
    Map<String, Object> parametros = const {},
  }) async => eventos.add((evento: evento, parametros: parametros));
}
