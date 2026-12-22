import 'package:tabloide_core/src/either/either.dart';
import 'package:tabloide_core/src/either/falha.dart';
import 'package:tabloide_core/src/features/links/repositories/funcionalidades_repository.dart';
import 'package:tabloide_core/src/responses/funcionalidades_response.dart';

const funcionalidadesLinksFake = FuncionalidadesResponse(
  linkProduto: true,
  linkCategoria: true,
);

final class FuncionalidadesRepositoryFake implements FuncionalidadesRepository {
  FuncionalidadesRepositoryFake({
    this.funcionalidades = const FuncionalidadesResponse(),
    this.falhaSimulada,
    this.atraso = Duration.zero,
  });

  FuncionalidadesResponse funcionalidades;

  Falha? falhaSimulada;

  final Duration atraso;

  int pedidos = 0;

  @override
  Future<Either<Falha, FuncionalidadesResponse>> obter() async {
    pedidos++;
    await Future<void>.delayed(atraso);
    return switch (falhaSimulada) {
      final falha? => Failure(falha),
      null => Success(funcionalidades),
    };
  }
}
