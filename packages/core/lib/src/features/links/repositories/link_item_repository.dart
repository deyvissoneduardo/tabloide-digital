import 'dart:typed_data';

import 'package:tabloide_core/src/either/either.dart';
import 'package:tabloide_core/src/either/falha.dart';
import 'package:tabloide_core/src/either/nada.dart';
import 'package:tabloide_core/src/features/links/models/formato_qr_code.dart';
import 'package:tabloide_core/src/responses/links_filial_response.dart';

abstract interface class LinkItemRepository {
  Future<Either<Falha, Uint8List>> qrCode(
    String filialId,
    String codigo, {
    FormatoQrCode formato,
    int tamanho,
  });

  Future<Either<Falha, Uint8List>> etiqueta(
    String filialId,
    String codigo, {
    required bool comPreco,
  });

  Future<Either<Falha, LinksFilialResponse>> listar(
    String filialId, {
    int pagina,
    String busca,
  });

  Future<Either<Falha, LinkFilialItemResponse>> definirAtivo(
    String filialId,
    String codigo, {
    required bool ativo,
  });

  Future<Either<Falha, QrCodeFilialResponse>> definirFilialAtiva(
    String filialId, {
    required bool ativo,
  });

  /// Liga ou desliga todos, inclusive o da filial (RN81).
  Future<Either<Falha, Nada>> definirTodos(
    String filialId, {
    required bool ativo,
  });
}
