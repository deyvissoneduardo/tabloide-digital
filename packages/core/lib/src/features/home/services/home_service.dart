import 'package:tabloide_core/src/either/either.dart';
import 'package:tabloide_core/src/either/falha.dart';
import 'package:tabloide_core/src/features/home/models/resumo_painel.dart';
import 'package:tabloide_core/src/responses/funcionalidades_response.dart';

abstract interface class HomeService {
  Future<Either<Falha, ResumoPainel>> buscarResumo(List<String> filialIds);

  Future<Either<Falha, FuncionalidadesResponse>> buscarFuncionalidades();
}
