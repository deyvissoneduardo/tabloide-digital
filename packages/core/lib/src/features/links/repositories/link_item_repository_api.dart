import 'dart:typed_data';

import 'package:tabloide_core/src/either/either.dart';
import 'package:tabloide_core/src/either/falha.dart';
import 'package:tabloide_core/src/either/nada.dart';
import 'package:tabloide_core/src/either/tentar.dart';
import 'package:tabloide_core/src/features/links/models/formato_qr_code.dart';
import 'package:tabloide_core/src/features/links/repositories/link_item_repository.dart';
import 'package:tabloide_core/src/http/rest_client.dart';
import 'package:tabloide_core/src/responses/links_filial_response.dart';

const _porPagina = 50;

String _caminho(String filialId) => '/painel/filiais/$filialId/links';

final class LinkItemRepositoryApi implements LinkItemRepository {
  const LinkItemRepositoryApi(this._client);

  final RestClient _client;

  @override
  Future<Either<Falha, Uint8List>> qrCode(
    String filialId,
    String codigo, {
    FormatoQrCode formato = FormatoQrCode.png,
    int tamanho = 512,
  }) => _chamar(
    () => _client.baixar(
      '${_caminho(filialId)}/$codigo/qrcode',
      query: {'formato': formato.name, 'tamanho': tamanho},
    ),
    (dados) => dados! as Uint8List,
  );

  @override
  Future<Either<Falha, Uint8List>> etiqueta(
    String filialId,
    String codigo, {
    required bool comPreco,
  }) => _chamar(
    () => _client.baixar(
      '${_caminho(filialId)}/$codigo/etiqueta',
      query: {'preco': comPreco ? 1 : 0},
    ),
    (dados) => dados! as Uint8List,
  );

  @override
  Future<Either<Falha, LinksFilialResponse>> listar(
    String filialId, {
    int pagina = 1,
    String busca = '',
  }) => _chamar(
    () => _client.get(
      _caminho(filialId),
      query: {
        'pagina': pagina,
        'porPagina': _porPagina,
        if (busca.trim() case final texto when texto.isNotEmpty) 'busca': texto,
      },
    ),
    LinksFilialResponse.fromJson,
  );

  @override
  Future<Either<Falha, LinkFilialItemResponse>> definirAtivo(
    String filialId,
    String codigo, {
    required bool ativo,
  }) => _chamar(
    () =>
        _client.patch('${_caminho(filialId)}/$codigo', corpo: {'ativo': ativo}),
    LinkFilialItemResponse.fromJson,
  );

  @override
  Future<Either<Falha, QrCodeFilialResponse>> definirFilialAtiva(
    String filialId, {
    required bool ativo,
  }) => _chamar(
    () =>
        _client.patch('${_caminho(filialId)}/filial', corpo: {'ativo': ativo}),
    (dados) => QrCodeFilialResponse.fromJson(switch (dados) {
      {'filial': final Object filial} => filial,
      _ => dados,
    }),
  );

  @override
  Future<Either<Falha, Nada>> definirTodos(
    String filialId, {
    required bool ativo,
  }) => _chamar(
    () => _client.patch(_caminho(filialId), corpo: {'ativo': ativo}),
    (_) => const Nada(),
  );

  Future<Either<Falha, T>> _chamar<T>(
    Future<RestResposta> Function() requisicao,
    T Function(Object? dados) converter,
  ) async {
    final resposta = await tentar(requisicao);
    return switch (resposta) {
      Failure(:final falha) => Failure(falha),
      Success(valor: RestResposta(status: 200 || 201 || 204, :final dados)) =>
        await tentar(() async => converter(dados)),
      Success(:final valor) => Failure(_falhaDa(valor)),
    };
  }

  Falha _falhaDa(RestResposta resposta) => switch (resposta.dados) {
    {
      'erro':
          {'codigo': final String codigo, 'mensagem': final String mensagem} &&
          final Map<dynamic, dynamic> erro,
    } =>
      FalhaApi(
        codigo: codigo,
        mensagem: mensagem,
        campos: _campos(erro['detalhes'], mensagem),
      ),
    _ => FalhaInesperada('HTTP ${resposta.status} sem corpo de erro'),
  };

  Map<String, List<String>> _campos(Object? detalhes, String mensagem) =>
      switch (detalhes) {
        {'campos': final Map<dynamic, dynamic> campos} => {
          for (final MapEntry(:key, :value) in campos.entries)
            if (value case final List<dynamic> mensagens)
              '$key': [
                for (final m in mensagens)
                  if (m is String) m,
              ],
        },
        {'campo': final String campo} => {
          campo: [mensagem],
        },
        _ => const {},
      };
}
