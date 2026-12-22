import 'package:flutter/foundation.dart';
import 'package:tabloide_web/src/features/categorias/categoria_form_estado.dart';
import 'package:tabloide_web/src/features/categorias/services/categoria_service_web.dart';
import 'package:tabloide_web/src/features/links/services/link_item_service_web.dart';
import 'package:tabloide_core/tabloide_core.dart';

class CategoriaFormController extends ChangeNotifier {
  CategoriaFormController(this._service, this._links, this._analytics);

  final CategoriaServiceWeb _service;

  final LinkItemServiceWeb _links;

  final Analytics _analytics;

  CategoriaFormEstado _estado = const CategoriaFormOcioso();
  String? _erroNome;
  bool _linkLiberado = false;
  int _abertura = 0;

  CategoriaFormEstado get estado => _estado;

  String? get erroNome => _erroNome;

  /// Só depois de a API confirmar: a chave do link nunca trava o cadastro.
  bool get linkLiberado => _linkLiberado;

  void reiniciar() {
    _estado = const CategoriaFormOcioso();
    _erroNome = null;
    _linkLiberado = false;
    _abertura++;
  }

  Future<void> carregarLiberacao() async {
    final abertura = _abertura;
    final resultado = await _links.funcionalidades();
    if (abertura != _abertura) return;
    if (resultado case Success(:final valor) when valor.linkCategoria) {
      _linkLiberado = true;
      notifyListeners();
    }
  }

  void limparErroNome() {
    if (_erroNome == null) return;
    _erroNome = null;
    notifyListeners();
  }

  Future<void> salvar({
    required String filialId,
    required String nome,
    CategoriaResponse? categoria,
    bool? linkAtivo,
  }) async {
    if (_estado is CategoriaFormEnviando) return;
    _estado = const CategoriaFormEnviando();
    _erroNome = null;
    notifyListeners();
    final request = CategoriaRequest(nome: nome, linkAtivo: linkAtivo);
    final resultado = switch (categoria) {
      final categoria? => await _service.renomear(
        filialId,
        categoria.id,
        request,
      ),
      null => await _service.criar(filialId, request),
    };
    switch (resultado) {
      case Success(:final valor):
        _estado = CategoriaFormConcluido(valor);
      case Failure(:final falha):
        _estado = CategoriaFormComFalha(falha);
        if (falha case FalhaApi(
          codigo: FuncionalidadesResponse.codigoNaoLiberada,
        )) {
          _linkLiberado = false;
        }
        _erroNome = switch (falha) {
          FalhaApi(codigo: 'CATEGORIA_JA_EXISTE', :final mensagem) => mensagem,
          FalhaApi(:final campos) => campos['nome']?.toSet().join('\n'),
          _ => null,
        };
    }
    notifyListeners();
    if (resultado.isSuccess) {
      await _analytics.registrarEvento(
        EventoAnalytics.categoriaSalva,
        parametros: {
          'modo': ModoFormulario.de(editando: categoria != null).name,
        },
      );
    }
  }
}
