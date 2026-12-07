import 'package:tabloide_core/src/erros/erro_api.dart';

/// Destino dos erros de API (Crashlytics no app, Analytics na web).
/// Nunca lança: falha ao registrar não pode afetar a chamada.
abstract interface class RegistroErros {
  Future<void> registrarErroApi(ErroApi erro, StackTrace? pilha);
}
