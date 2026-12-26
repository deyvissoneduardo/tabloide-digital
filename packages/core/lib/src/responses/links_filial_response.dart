import 'package:tabloide_core/src/features/links/models/situacao_link.dart';
import 'package:tabloide_core/src/features/links/models/tipo_link.dart';

final class LinksFilialResponse {
  const LinksFilialResponse({
    required this.filial,
    required this.itens,
    required this.total,
  });

  factory LinksFilialResponse.fromJson(Object? json) => switch (json) {
    {
      'filial': final Object filial,
      'itens': final List<dynamic> itens,
      'total': final int total,
    } =>
      LinksFilialResponse(
        filial: QrCodeFilialResponse.fromJson(filial),
        itens: [
          for (final item in itens) LinkFilialItemResponse.fromJson(item),
        ],
        total: total,
      ),
    _ => throw const FormatException('Lista de QR Codes fora do formato'),
  };

  final QrCodeFilialResponse filial;

  final List<LinkFilialItemResponse> itens;

  final int total;
}

final class QrCodeFilialResponse {
  const QrCodeFilialResponse({
    required this.nome,
    required this.url,
    required this.ativo,
  });

  factory QrCodeFilialResponse.fromJson(Object? json) => switch (json) {
    {
      'nome': final String nome,
      'url': final String url,
      'ativo': final bool ativo,
    } =>
      QrCodeFilialResponse(nome: nome, url: url, ativo: ativo),
    _ => throw const FormatException('QR Code da filial fora do formato'),
  };

  final String nome;

  final String url;

  final bool ativo;

  QrCodeFilialResponse comAtivo({required bool ativo}) =>
      QrCodeFilialResponse(nome: nome, url: url, ativo: ativo);

  @override
  bool operator ==(Object other) =>
      other is QrCodeFilialResponse &&
      other.nome == nome &&
      other.url == url &&
      other.ativo == ativo;

  @override
  int get hashCode => Object.hash(nome, url, ativo);

  @override
  String toString() => 'QrCodeFilialResponse($nome, ativo: $ativo)';
}

final class LinkFilialItemResponse {
  const LinkFilialItemResponse({
    required this.codigo,
    required this.tipo,
    required this.nome,
    required this.situacao,
    required this.ativo,
    required this.url,
    required this.acessos,
  });

  factory LinkFilialItemResponse.fromJson(Object? json) => switch (json) {
    {
      'codigo': final String codigo,
      'tipo': final String tipo,
      'nome': final String nome,
      'situacao': final String situacao,
      'ativo': final bool ativo,
      'url': final String url,
      'acessos': final int acessos,
    } =>
      LinkFilialItemResponse(
        codigo: codigo,
        tipo:
            TipoLink.doCodigo(tipo) ??
            (throw FormatException('Tipo de link desconhecido', tipo)),
        nome: nome,
        situacao:
            SituacaoLink.doCodigo(situacao) ??
            (throw FormatException('Situação de link desconhecida', situacao)),
        ativo: ativo,
        url: url,
        acessos: acessos,
      ),
    _ => throw const FormatException('QR Code do item fora do formato'),
  };

  final String codigo;

  final TipoLink tipo;

  final String nome;

  final SituacaoLink situacao;

  final bool ativo;

  final String url;

  final int acessos;

  LinkFilialItemResponse comAtivo({required bool ativo}) =>
      LinkFilialItemResponse(
        codigo: codigo,
        tipo: tipo,
        nome: nome,
        situacao: situacao,
        ativo: ativo,
        url: url,
        acessos: acessos,
      );

  @override
  bool operator ==(Object other) =>
      other is LinkFilialItemResponse &&
      other.codigo == codigo &&
      other.tipo == tipo &&
      other.nome == nome &&
      other.situacao == situacao &&
      other.ativo == ativo &&
      other.url == url &&
      other.acessos == acessos;

  @override
  int get hashCode =>
      Object.hash(codigo, tipo, nome, situacao, ativo, url, acessos);

  @override
  String toString() => 'LinkFilialItemResponse($codigo, $nome, ativo: $ativo)';
}
