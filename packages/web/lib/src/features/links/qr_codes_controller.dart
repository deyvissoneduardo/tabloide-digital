import 'package:flutter/foundation.dart';
import 'package:tabloide_web/src/features/links/qr_codes_estado.dart';
import 'package:tabloide_web/src/features/links/services/link_item_service_web.dart';
import 'package:tabloide_core/tabloide_core.dart';

/// As ações devolvem a `Falha` para a tela avisar, ou `null` se deu certo.
class QrCodesController extends ChangeNotifier {
  QrCodesController(this._service);

  final LinkItemServiceWeb _service;

  QrCodesEstado _estado = const QrCodesCarregando();
  String? _filialId;
  String _busca = '';
  int _pagina = 1;
  int _pedido = 0;
  bool _buscando = false;
  bool _carregandoMais = false;
  bool _alterandoFilial = false;
  bool? _lote;
  final _alterando = <String>{};

  QrCodesEstado get estado => _estado;

  String? get filialId => _filialId;

  String get busca => _busca;

  bool get buscando => _buscando;

  bool get carregandoMais => _carregandoMais;

  bool get alterandoFilial => _alterandoFilial;

  /// Lote em andamento: `true` ativando, `false` desativando, `null` nenhum.
  bool? get lote => _lote;

  bool get ocupado =>
      _lote != null || _alterandoFilial || _alterando.isNotEmpty;

  bool alterando(String codigo) => _alterando.contains(codigo);

  Future<void> abrir(String filialId) {
    _filialId = filialId;
    _busca = '';
    _alterandoFilial = false;
    _lote = null;
    _alterando.clear();
    return recarregar();
  }

  Future<void> recarregar() {
    _estado = const QrCodesCarregando();
    notifyListeners();
    return _listar();
  }

  Future<void> buscar(String texto) async {
    final busca = texto.trim();
    if (busca == _busca || _estado is! QrCodesCarregados) return;
    _busca = busca;
    _buscando = true;
    notifyListeners();
    await _listar();
  }

  Future<void> _listar() async {
    final filialId = _filialId;
    if (filialId == null) return;
    final pedido = ++_pedido;
    _carregandoMais = false;
    final resultado = await _service.listar(filialId, busca: _busca);
    if (pedido != _pedido) return;
    _pagina = 1;
    _buscando = false;
    _estado = switch (resultado) {
      Success(:final valor) => QrCodesCarregados(
        filial: valor.filial,
        itens: valor.itens,
        total: valor.total,
      ),
      Failure(:final falha) => QrCodesComFalha(falha),
    };
    notifyListeners();
  }

  Future<Falha?> carregarMais() async {
    final filialId = _filialId;
    if (filialId == null || _carregandoMais || _buscando || _lote != null) {
      return null;
    }
    final pedido = _pedido;
    _carregandoMais = true;
    notifyListeners();
    final resultado = await _service.listar(
      filialId,
      pagina: _pagina + 1,
      busca: _busca,
    );
    if (pedido != _pedido) return null;
    _carregandoMais = false;
    Falha? erro;
    switch ((resultado, _estado)) {
      case (Success(:final valor), final QrCodesCarregados atual):
        final vistos = {for (final item in atual.itens) item.codigo};
        final itens = [
          ...atual.itens,
          for (final item in valor.itens)
            if (!vistos.contains(item.codigo)) item,
        ];
        _pagina++;
        _estado = QrCodesCarregados(
          filial: atual.filial,
          itens: itens,
          total: valor.itens.isEmpty ? itens.length : valor.total,
        );
      case (Failure(:final falha), _):
        erro = falha;
      case _:
        break;
    }
    notifyListeners();
    return erro;
  }

  Future<Falha?> definirItem(
    LinkFilialItemResponse item, {
    required bool ativo,
  }) async {
    final filialId = _filialId;
    if (filialId == null || !_alterando.add(item.codigo)) return null;
    _trocarItem(item.comAtivo(ativo: ativo));
    notifyListeners();
    final resultado = await _service.definirAtivo(
      filialId,
      item.codigo,
      ativo: ativo,
    );
    if (filialId != _filialId) return null;
    _alterando.remove(item.codigo);
    _trocarItem(switch (resultado) {
      Success(:final valor) => valor,
      Failure() => item,
    });
    notifyListeners();
    return _falhaDe(resultado);
  }

  Future<Falha?> definirFilial({required bool ativo}) async {
    final filialId = _filialId;
    final antes = _estado;
    if (filialId == null || antes is! QrCodesCarregados || _alterandoFilial) {
      return null;
    }
    _alterandoFilial = true;
    _estado = antes.comFilial(antes.filial.comAtivo(ativo: ativo));
    notifyListeners();
    final resultado = await _service.definirFilialAtiva(filialId, ativo: ativo);
    if (filialId != _filialId) return null;
    _alterandoFilial = false;
    if (_estado case final QrCodesCarregados atual) {
      _estado = atual.comFilial(switch (resultado) {
        Success(:final valor) => valor,
        Failure() => antes.filial,
      });
    }
    notifyListeners();
    return _falhaDe(resultado);
  }

  Future<Falha?> definirTodos({required bool ativo}) async {
    final filialId = _filialId;
    if (filialId == null || ocupado) return null;
    _lote = ativo;
    notifyListeners();
    final resultado = await _service.definirTodos(filialId, ativo: ativo);
    if (filialId != _filialId) return null;
    if (resultado.isSuccess) await _listar();
    if (filialId != _filialId) return null;
    _lote = null;
    notifyListeners();
    return _falhaDe(resultado);
  }

  void _trocarItem(LinkFilialItemResponse item) {
    if (_estado case final QrCodesCarregados atual) {
      _estado = atual.comItem(item);
    }
  }

  Falha? _falhaDe<T>(Either<Falha, T> resultado) => switch (resultado) {
    Failure(:final falha) => falha,
    Success() => null,
  };
}
