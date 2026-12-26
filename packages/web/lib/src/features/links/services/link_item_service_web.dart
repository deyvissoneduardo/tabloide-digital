import 'dart:typed_data';

import 'package:tabloide_core/tabloide_core.dart';

final class LinkItemServiceWeb {
  const LinkItemServiceWeb(this._links, this._funcionalidades, this._lojista);

  final LinkItemRepository _links;

  final FuncionalidadesRepository _funcionalidades;

  final LojistaRepository _lojista;

  Future<Either<Falha, FuncionalidadesResponse>> funcionalidades() =>
      _funcionalidades.obter();

  Future<Either<Falha, LojistaResponse>> lojista() => _lojista.obter();

  Future<Either<Falha, Uint8List>> qrCode(
    String filialId,
    String codigo, {
    FormatoQrCode formato = FormatoQrCode.png,
    int tamanho = 512,
  }) => _links.qrCode(filialId, codigo, formato: formato, tamanho: tamanho);

  Future<Either<Falha, Uint8List>> etiqueta(
    String filialId,
    String codigo, {
    required bool comPreco,
  }) => _links.etiqueta(filialId, codigo, comPreco: comPreco);

  Future<Either<Falha, LinksFilialResponse>> listar(
    String filialId, {
    int pagina = 1,
    String busca = '',
  }) => _links.listar(filialId, pagina: pagina, busca: busca);

  Future<Either<Falha, LinkFilialItemResponse>> definirAtivo(
    String filialId,
    String codigo, {
    required bool ativo,
  }) => _links.definirAtivo(filialId, codigo, ativo: ativo);

  Future<Either<Falha, QrCodeFilialResponse>> definirFilialAtiva(
    String filialId, {
    required bool ativo,
  }) => _links.definirFilialAtiva(filialId, ativo: ativo);

  Future<Either<Falha, Nada>> definirTodos(
    String filialId, {
    required bool ativo,
  }) => _links.definirTodos(filialId, ativo: ativo);
}
