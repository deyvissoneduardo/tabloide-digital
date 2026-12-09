import 'package:tabloide_core/src/features/filiais/models/endereco.dart';

final class FilialResponse {
  const FilialResponse({
    required this.id,
    required this.nome,
    required this.endereco,
    required this.fusoHorario,
    required this.codigoPublico,
    required this.urlPublica,
    required this.criadaEm,
    required this.atualizadaEm,
    this.sePanfleto = false,
    this.whatsapp,
    this.whatsappMensagem,
  });

  factory FilialResponse.fromJson(Object? json) => switch (json) {
    {
          'id': final String id,
          'nome': final String nome,
          'endereco': final Object endereco,
          'fusoHorario': final String fusoHorario,
          'codigoPublico': final String codigoPublico,
          'urlPublica': final String urlPublica,
          'criadaEm': final String criadaEm,
          'atualizadaEm': final String atualizadaEm,
          'sePanfleto': final bool sePanfleto,
        } &&
        final Map<dynamic, dynamic> mapa =>
      FilialResponse(
        id: id,
        nome: nome,
        endereco: Endereco.fromJson(endereco),
        fusoHorario: fusoHorario,
        codigoPublico: codigoPublico,
        urlPublica: urlPublica,
        criadaEm: DateTime.parse(criadaEm),
        atualizadaEm: DateTime.parse(atualizadaEm),
        sePanfleto: sePanfleto,
        whatsapp: _textoOpcional(mapa['whatsapp']),
        whatsappMensagem: _textoOpcional(mapa['whatsappMensagem']),
      ),
    _ => throw const FormatException('Filial fora do formato esperado'),
  };

  final String id;

  final String nome;

  final Endereco endereco;

  final String fusoHorario;

  final String codigoPublico;

  final String urlPublica;

  final DateTime criadaEm;

  final DateTime atualizadaEm;

  final bool sePanfleto;

  /// Número em E.164 (`+5511987654321`), ou `null` sem WhatsApp.
  final String? whatsapp;

  /// `null` = a página usa `mensagemWhatsappPadrao`.
  final String? whatsappMensagem;

  @override
  bool operator ==(Object other) =>
      other is FilialResponse &&
      other.id == id &&
      other.nome == nome &&
      other.endereco == endereco &&
      other.fusoHorario == fusoHorario &&
      other.codigoPublico == codigoPublico &&
      other.urlPublica == urlPublica &&
      other.criadaEm == criadaEm &&
      other.atualizadaEm == atualizadaEm &&
      other.sePanfleto == sePanfleto &&
      other.whatsapp == whatsapp &&
      other.whatsappMensagem == whatsappMensagem;

  @override
  int get hashCode => Object.hash(
    id,
    nome,
    endereco,
    fusoHorario,
    codigoPublico,
    urlPublica,
    criadaEm,
    atualizadaEm,
    sePanfleto,
    whatsapp,
    whatsappMensagem,
  );

  @override
  String toString() =>
      'FilialResponse(id: $id, nome: $nome, sePanfleto: $sePanfleto, '
      'whatsapp: $whatsapp)';
}

String? _textoOpcional(Object? valor) => switch (valor) {
  final String texto when texto.isNotEmpty => texto,
  _ => null,
};
