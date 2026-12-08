import 'package:tabloide_core/src/analytics/evento_analytics.dart';

/// Registro de telas e eventos de uso. Nunca lança: falha de analytics não
/// pode afetar o fluxo do lojista. Parâmetros: só `String` ou `num` (regra
/// do Firebase) e nunca dado pessoal (e-mail, CNPJ, nome, telefone).
abstract interface class Analytics {
  Future<void> registrarTela(String nome);

  Future<void> registrarEvento(
    EventoAnalytics evento, {
    Map<String, Object> parametros = const {},
  });
}
