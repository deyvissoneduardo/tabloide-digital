import 'package:dio/dio.dart';
import 'package:tabloide_core/src/erros/erro_api.dart';
import 'package:tabloide_core/src/erros/registro_erros.dart';

/// Registra 5xx, falta de conexão e falhas inesperadas das chamadas.
/// 4xx são respostas de negócio (senha errada, validação…) e ficam de fora;
/// cancelamento é intencional e também fica de fora.
final class ErroApiInterceptor extends Interceptor {
  ErroApiInterceptor(this._registro);

  final RegistroErros _registro;

  static const _semConexao = {
    DioExceptionType.connectionError,
    DioExceptionType.connectionTimeout,
    DioExceptionType.sendTimeout,
    DioExceptionType.receiveTimeout,
  };

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (_erroDe(err) case final erro?) {
      await _registro.registrarErroApi(erro, err.stackTrace);
    }
    handler.next(err);
  }

  ErroApi? _erroDe(DioException err) {
    final status = err.response?.statusCode;
    final tipo = switch (err.type) {
      DioExceptionType.cancel => null,
      DioExceptionType.badResponse when status != null && status < 500 => null,
      DioExceptionType.badResponse => TipoErroApi.servidor,
      final t when _semConexao.contains(t) => TipoErroApi.semConexao,
      _ => TipoErroApi.inesperado,
    };
    if (tipo == null) return null;
    return ErroApi(
      tipo: tipo,
      metodo: err.requestOptions.method,
      caminho: err.requestOptions.uri.path,
      status: status,
      codigo: switch (err.response?.data) {
        {'erro': {'codigo': final String codigo}} => codigo,
        _ => null,
      },
    );
  }
}
