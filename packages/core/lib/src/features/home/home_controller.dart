import 'package:flutter/foundation.dart';
import 'package:tabloide_core/src/either/either.dart';
import 'package:tabloide_core/src/features/home/home_estado.dart';
import 'package:tabloide_core/src/features/home/services/home_service.dart';
import 'package:tabloide_core/src/responses/funcionalidades_response.dart';

class HomeController extends ChangeNotifier {
  HomeController(this._service);

  final HomeService _service;

  SecaoPainel _secao = SecaoPainel.inicio;
  ResumoEstado _resumo = const ResumoCarregando();
  List<String>? _filialIds;
  FuncionalidadesResponse _funcionalidades = const FuncionalidadesResponse();
  int _pedidoFuncionalidades = 0;

  SecaoPainel get secao => _secao;

  ResumoEstado get resumo => _resumo;

  List<String>? get filialIds => _filialIds;

  FuncionalidadesResponse get funcionalidades => _funcionalidades;

  /// Seções do menu, na ordem. Use a posição nesta lista, nunca `index`.
  List<SecaoPainel> get secoes => [
    for (final secao in SecaoPainel.values)
      if (secao != SecaoPainel.qrCodes || _funcionalidades.algumLink) secao,
  ];

  void selecionar(SecaoPainel secao) {
    if (secao == _secao) return;
    _secao = secao;
    notifyListeners();
  }

  /// Em falha, mantém o menu como está.
  Future<void> carregarFuncionalidades() async {
    final pedido = ++_pedidoFuncionalidades;
    final resultado = await _service.buscarFuncionalidades();
    if (pedido != _pedidoFuncionalidades) return;
    if (resultado case Success(:final valor) when valor != _funcionalidades) {
      _funcionalidades = valor;
      if (!secoes.contains(_secao)) _secao = SecaoPainel.inicio;
      notifyListeners();
    }
  }

  /// Ao sair: a próxima conta não herda a seção nem a liberação desta.
  void limpar() {
    _pedidoFuncionalidades++;
    _secao = SecaoPainel.inicio;
    _funcionalidades = const FuncionalidadesResponse();
    notifyListeners();
  }

  Future<void> carregarResumo(List<String> filialIds) async {
    final pedido = List<String>.unmodifiable(filialIds);
    _filialIds = pedido;
    _resumo = const ResumoCarregando();
    notifyListeners();
    final resultado = await _service.buscarResumo(pedido);
    if (!identical(pedido, _filialIds)) return;
    _resumo = switch (resultado) {
      Success(:final valor) => ResumoCarregado(valor),
      Failure(:final falha) => ResumoComFalha(falha),
    };
    notifyListeners();
  }
}
