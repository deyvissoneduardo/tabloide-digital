import 'package:tabloide_core/src/erros/erro_api.dart';
import 'package:tabloide_core/src/erros/registro_erros.dart';

class RegistroErrosFake implements RegistroErros {
  final erros = <ErroApi>[];

  @override
  Future<void> registrarErroApi(ErroApi erro, StackTrace? pilha) async =>
      erros.add(erro);
}
