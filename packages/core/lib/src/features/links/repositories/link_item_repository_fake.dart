import 'dart:typed_data';

import 'package:tabloide_core/src/either/either.dart';
import 'package:tabloide_core/src/either/falha.dart';
import 'package:tabloide_core/src/either/nada.dart';
import 'package:tabloide_core/src/features/filiais/repositories/filial_repository_fake.dart';
import 'package:tabloide_core/src/features/links/models/formato_qr_code.dart';
import 'package:tabloide_core/src/features/links/models/situacao_link.dart';
import 'package:tabloide_core/src/features/links/models/tipo_link.dart';
import 'package:tabloide_core/src/features/links/repositories/link_item_repository.dart';
import 'package:tabloide_core/src/responses/links_filial_response.dart';

const qrCodeFilialFake = QrCodeFilialResponse(
  nome: 'Centro',
  url: 'https://tabloide.app/f/k7Qm2xPa',
  ativo: true,
);

const linksFilialFake = [
  LinkFilialItemResponse(
    codigo: 'c4Rk3mXa',
    tipo: TipoLink.categoria,
    nome: 'Mercearia',
    situacao: SituacaoLink.noAr,
    ativo: true,
    url: 'https://tabloide.app/f/k7Qm2xPa/c4Rk3mXa',
    acessos: 120,
  ),
  LinkFilialItemResponse(
    codigo: 'p8Rk3mXa',
    tipo: TipoLink.produto,
    nome: 'Arroz Tipo 1',
    situacao: SituacaoLink.noAr,
    ativo: true,
    url: 'https://tabloide.app/f/k7Qm2xPa/p8Rk3mXa',
    acessos: 37,
  ),
  LinkFilialItemResponse(
    codigo: 'w4Tn9cHb',
    tipo: TipoLink.produto,
    nome: 'Leite 1L',
    situacao: SituacaoLink.vencido,
    ativo: false,
    url: 'https://tabloide.app/f/k7Qm2xPa/w4Tn9cHb',
    acessos: 1,
  ),
];

final class LinkItemRepositoryFake implements LinkItemRepository {
  LinkItemRepositoryFake({
    this.filial = qrCodeFilialFake,
    List<LinkFilialItemResponse> itens = linksFilialFake,
    this.porPagina = 50,
    this.falhaSimulada,
    this.atraso = Duration.zero,
  }) : itens = [...itens];

  QrCodeFilialResponse filial;

  final List<LinkFilialItemResponse> itens;

  final int porPagina;

  Falha? falhaSimulada;

  final Duration atraso;

  /// Cada chamada em uma linha, na ordem: "qrcode p8Rk3mXa png 512".
  final chamadas = <String>[];

  @override
  Future<Either<Falha, Uint8List>> qrCode(
    String filialId,
    String codigo, {
    FormatoQrCode formato = FormatoQrCode.png,
    int tamanho = 512,
  }) => _responder(
    'qrcode $codigo ${formato.name} $tamanho',
    () => pngQrCodeFake,
  );

  @override
  Future<Either<Falha, Uint8List>> etiqueta(
    String filialId,
    String codigo, {
    required bool comPreco,
  }) => _responder(
    'etiqueta $codigo ${comPreco ? 'com' : 'sem'} preço',
    () => Uint8List.fromList('%PDF-1.7'.codeUnits),
  );

  @override
  Future<Either<Falha, LinksFilialResponse>> listar(
    String filialId, {
    int pagina = 1,
    String busca = '',
  }) => _responder('listar $filialId $pagina "$busca"', () {
    final achados = [
      for (final item in itens)
        if (item.nome.toLowerCase().contains(busca.toLowerCase())) item,
    ];
    return LinksFilialResponse(
      filial: filial,
      itens: achados.skip((pagina - 1) * porPagina).take(porPagina).toList(),
      total: achados.length,
    );
  });

  @override
  Future<Either<Falha, LinkFilialItemResponse>> definirAtivo(
    String filialId,
    String codigo, {
    required bool ativo,
  }) => _responder('item $codigo $ativo', () {
    final i = itens.indexWhere((item) => item.codigo == codigo);
    return itens[i] = itens[i].comAtivo(ativo: ativo);
  });

  @override
  Future<Either<Falha, QrCodeFilialResponse>> definirFilialAtiva(
    String filialId, {
    required bool ativo,
  }) =>
      _responder('filial $ativo', () => filial = filial.comAtivo(ativo: ativo));

  @override
  Future<Either<Falha, Nada>> definirTodos(
    String filialId, {
    required bool ativo,
  }) => _responder('todos $ativo', () {
    filial = filial.comAtivo(ativo: ativo);
    for (var i = 0; i < itens.length; i++) {
      itens[i] = itens[i].comAtivo(ativo: ativo);
    }
    return const Nada();
  });

  Future<Either<Falha, T>> _responder<T>(
    String chamada,
    T Function() acao,
  ) async {
    chamadas.add(chamada);
    await Future<void>.delayed(atraso);
    return switch (falhaSimulada) {
      final falha? => Failure(falha),
      null => Success(acao()),
    };
  }
}
