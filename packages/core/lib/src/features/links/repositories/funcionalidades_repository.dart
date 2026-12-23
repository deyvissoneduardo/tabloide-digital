import 'package:tabloide_core/src/either/either.dart';
import 'package:tabloide_core/src/either/falha.dart';
import 'package:tabloide_core/src/responses/funcionalidades_response.dart';

abstract interface class FuncionalidadesRepository {
  Future<Either<Falha, FuncionalidadesResponse>> obter();
}
