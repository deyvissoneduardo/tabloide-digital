import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tabloide_core/tabloide_core.dart';

/// Salva o arquivo no aparelho ou abre o compartilhar do sistema.
class ArquivoServiceApp {
  ArquivoServiceApp({
    Future<Uri?> Function(ArquivoLink arquivo)? salvarNoSistema,
    Future<ShareResult> Function(ShareParams params)? compartilharNoSistema,
  }) : _salvar =
           salvarNoSistema ??
           ((arquivo) => FilePicker.saveFile(
             fileName: arquivo.nome,
             bytes: arquivo.bytes,
             mimeType: arquivo.tipoMime,
           )),
       _compartilhar = compartilharNoSistema ?? SharePlus.instance.share;

  final Future<Uri?> Function(ArquivoLink arquivo) _salvar;

  final Future<ShareResult> Function(ShareParams params) _compartilhar;

  /// `false` = o lojista cancelou.
  Future<bool> salvar(ArquivoLink arquivo) async =>
      await _salvar(arquivo) != null;

  Future<void> compartilhar(ArquivoLink arquivo) => _compartilhar(
    ShareParams(
      files: [
        XFile.fromData(
          arquivo.bytes,
          name: arquivo.nome,
          mimeType: arquivo.tipoMime,
        ),
      ],
      fileNameOverrides: [arquivo.nome],
    ),
  );
}
