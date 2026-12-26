import 'package:flutter/foundation.dart';
import 'package:tabloide_app/src/features/links/services/link_item_service_app.dart';
import 'package:tabloide_core/tabloide_core.dart';

const _tamanhoDownload = 2048;

class LinkItemController extends ChangeNotifier {
  LinkItemController(this._service);

  final LinkItemServiceApp _service;

  String? _codigo;
  Uint8List? _qrCode;
  bool _qrCodeFalhou = false;
  bool _contaAtiva = true;
  DownloadLink? _baixando;

  /// Código do link aberto: a tela ignora o estado de outro item.
  String? get codigo => _codigo;

  Uint8List? get qrCode => _qrCode;

  bool get qrCodeFalhou => _qrCodeFalhou;

  /// Sem resposta do lojista, não avisa nada.
  bool get contaAtiva => _contaAtiva;

  DownloadLink? get baixando => _baixando;

  Future<void> abrir(String filialId, String codigo) async {
    _codigo = codigo;
    _qrCode = null;
    _qrCodeFalhou = false;
    _contaAtiva = true;
    _baixando = null;
    notifyListeners();
    await Future.wait([
      _carregarQrCode(filialId, codigo),
      _carregarConta(codigo),
    ]);
  }

  Future<void> _carregarQrCode(String filialId, String codigo) async {
    final resultado = await _service.qrCode(filialId, codigo);
    if (codigo != _codigo) return;
    switch (resultado) {
      case Success(:final valor):
        _qrCode = valor;
      case Failure():
        _qrCodeFalhou = true;
    }
    notifyListeners();
  }

  Future<void> _carregarConta(String codigo) async {
    final resultado = await _service.lojista();
    if (codigo != _codigo) return;
    if (resultado case Success(:final valor)) {
      _contaAtiva = valor.status == 'ATIVO';
      notifyListeners();
    }
  }

  Future<Either<Falha, ArquivoLink>> baixar(
    String filialId,
    ItemDoLink item,
    DownloadLink download, {
    required bool comPreco,
  }) async {
    final codigo = item.link.codigo;
    _baixando = download;
    notifyListeners();
    final resultado = switch (download) {
      DownloadLink.png => await _service.qrCode(
        filialId,
        codigo,
        tamanho: _tamanhoDownload,
      ),
      DownloadLink.svg => await _service.qrCode(
        filialId,
        codigo,
        formato: FormatoQrCode.svg,
      ),
      DownloadLink.etiqueta => await _service.etiqueta(
        filialId,
        codigo,
        comPreco: comPreco,
      ),
    };
    if (codigo == _codigo) {
      _baixando = null;
      notifyListeners();
    }
    return switch (resultado) {
      Failure(:final falha) => Failure(falha),
      Success(:final valor) => Success(switch (download) {
        DownloadLink.png => ArquivoLink.qrCode(
          item.nome,
          FormatoQrCode.png,
          valor,
        ),
        DownloadLink.svg => ArquivoLink.qrCode(
          item.nome,
          FormatoQrCode.svg,
          valor,
        ),
        DownloadLink.etiqueta => ArquivoLink.etiqueta(item.nome, valor),
      }),
    };
  }
}
