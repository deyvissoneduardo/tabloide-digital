import 'package:flutter/foundation.dart';
import 'package:tabloide_core/tabloide_core.dart';
import 'package:tabloide_web/src/features/filiais/filiais_estado.dart';
import 'package:tabloide_web/src/features/filiais/services/filial_service_web.dart';

class FiliaisController extends ChangeNotifier {
  FiliaisController(this._service, this._analytics);

  final FilialServiceWeb _service;

  final Analytics _analytics;

  FiliaisEstado _estado = const FiliaisCarregando();
  FilialResponse? _emUso;

  FiliaisEstado get estado => _estado;

  FilialResponse? get emUso => _emUso;

  List<FilialResponse> get filiais => switch (_estado) {
    FiliaisCarregadas(:final filiais) => filiais,
    _ => const [],
  };

  bool get podeExcluir => filiais.length > 1;

  Future<void> carregar() async {
    _estado = const FiliaisCarregando();
    notifyListeners();
    final resultado = await _service.listar();
    switch (resultado) {
      case Success(:final valor):
        _atualizar(valor);
      case Failure(:final falha):
        _estado = FiliaisComFalha(falha);
    }
    notifyListeners();
  }

  void limpar() {
    _estado = const FiliaisCarregando();
    _emUso = null;
    notifyListeners();
  }

  Future<void> usar(FilialResponse filial) async {
    _emUso = filial;
    notifyListeners();
    await _analytics.registrarEvento(EventoAnalytics.filialSelecionada);
  }

  void salva(FilialResponse filial) {
    final existe = filiais.any((f) => f.id == filial.id);
    _atualizar([
      for (final f in filiais) f.id == filial.id ? filial : f,
      if (!existe) filial,
    ]);
    notifyListeners();
  }

  Future<Either<Falha, Nada>> excluir(FilialResponse filial) async {
    final resultado = await _service.excluir(filial.id);
    if (resultado.isSuccess) {
      _atualizar([
        for (final f in filiais)
          if (f.id != filial.id) f,
      ]);
      notifyListeners();
    }
    return resultado;
  }

  void _atualizar(List<FilialResponse> filiais) {
    _estado = FiliaisCarregadas(List.unmodifiable(filiais));
    final atual = filiais.where((f) => f.id == _emUso?.id).firstOrNull;
    _emUso = atual ?? (filiais.length == 1 ? filiais.single : null);
  }
}
