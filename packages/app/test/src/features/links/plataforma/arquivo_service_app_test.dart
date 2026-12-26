import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tabloide_app/tabloide_app.dart';

void main() {
  group('Funcionalidade: entregar arquivo no app', () {
    final arquivo = ArquivoLink.etiqueta('Café', Uint8List.fromList([1, 2]));

    for (final (caso, uri, salvo) in [
      ('salvo', Uri.parse('file:///etiqueta-cafe.pdf'), true),
      ('cancelado', null, false),
    ]) {
      test('Cenário: Dado o salvar $caso, então devolvo $salvo', () async {
        final service = ArquivoServiceApp(salvarNoSistema: (_) async => uri);

        expect(await service.salvar(arquivo), salvo);
      });
    }

    test('Cenário: Dado compartilhar, então o sistema recebe o arquivo com nome e tipo', () async {
      late ShareParams recebido;
      final service = ArquivoServiceApp(
        compartilharNoSistema: (params) async {
          recebido = params;
          return ShareResult.unavailable;
        },
      );

      await service.compartilhar(arquivo);

      expect(recebido.fileNameOverrides, ['etiqueta-cafe.pdf']);
      expect(recebido.files?.single.mimeType, 'application/pdf');
      expect(await recebido.files?.single.readAsBytes(), arquivo.bytes);
    });
  });
}
