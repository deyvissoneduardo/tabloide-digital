import 'package:file_picker/file_picker.dart';
import 'package:tabloide_core/tabloide_core.dart';

/// Baixa o arquivo pelo navegador, sem perguntar onde salvar.
class ArquivoServiceWeb {
  ArquivoServiceWeb({
    Future<void> Function(ArquivoLink arquivo)? baixarNoNavegador,
  }) : _baixar =
           baixarNoNavegador ??
           ((arquivo) => FilePicker.saveFile(
             fileName: arquivo.nome,
             bytes: arquivo.bytes,
             mimeType: arquivo.tipoMime,
           ));

  final Future<void> Function(ArquivoLink arquivo) _baixar;

  Future<void> baixar(ArquivoLink arquivo) => _baixar(arquivo);
}
