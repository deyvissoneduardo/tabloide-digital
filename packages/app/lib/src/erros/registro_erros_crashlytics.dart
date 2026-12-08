import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:tabloide_core/tabloide_core.dart';

/// Erros de API como non-fatal no Firebase Crashlytics (só Android/iOS).
class RegistroErrosCrashlytics implements RegistroErros {
  RegistroErrosCrashlytics([this._instancia]);

  final FirebaseCrashlytics? _instancia;

  @override
  Future<void> registrarErroApi(ErroApi erro, StackTrace? pilha) async {
    try {
      await (_instancia ?? FirebaseCrashlytics.instance).recordError(
        erro,
        pilha,
        reason: erro.toString(),
        information: [
          for (final MapEntry(:key, :value) in erro.dados.entries)
            '$key: $value',
        ],
      );
    } on Object catch (falha) {
      debugPrint('Crashlytics indisponível: $falha');
    }
  }
}

/// Liga o Crashlytics aos erros não tratados do Flutter e da plataforma.
/// Em debug a coleta fica desligada para não poluir o painel com erros de dev.
Future<void> configurarCrashlytics([FirebaseCrashlytics? instancia]) async {
  final crashlytics = instancia ?? FirebaseCrashlytics.instance;
  await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
  FlutterError.onError = crashlytics.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (erro, pilha) {
    crashlytics.recordError(erro, pilha, fatal: true);
    return true;
  };
}
