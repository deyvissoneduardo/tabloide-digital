import 'package:tabloide_core/tabloide_core.dart';

final class HomeServiceApp implements HomeService {
  const HomeServiceApp(this._repository, this._funcionalidades);

  final HomeRepository _repository;

  final FuncionalidadesRepository _funcionalidades;

  @override
  Future<Either<Falha, ResumoPainel>> buscarResumo(List<String> filialIds) =>
      _repository.buscarResumo(filialIds);

  @override
  Future<Either<Falha, FuncionalidadesResponse>> buscarFuncionalidades() =>
      _funcionalidades.obter();
}
