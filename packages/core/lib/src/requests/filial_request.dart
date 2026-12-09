import 'package:tabloide_core/src/features/filiais/models/endereco.dart';

final class FilialRequest {
  const FilialRequest({
    required this.nome,
    required this.endereco,
    required this.fusoHorario,
    this.sePanfleto = false,
    this.whatsapp,
    this.whatsappMensagem,
  });

  final String nome;

  final Endereco endereco;

  final String fusoHorario;

  final bool sePanfleto;

  /// `null` limpa o número da filial.
  final String? whatsapp;

  /// `null` usa a mensagem padrão.
  final String? whatsappMensagem;

  Map<String, Object?> toJson() => {
    'nome': nome,
    'endereco': endereco.toJson(),
    'fusoHorario': fusoHorario,
    'sePanfleto': sePanfleto,
    'whatsapp': whatsapp,
    'whatsappMensagem': whatsappMensagem,
  };

  @override
  bool operator ==(Object other) =>
      other is FilialRequest &&
      other.nome == nome &&
      other.endereco == endereco &&
      other.fusoHorario == fusoHorario &&
      other.sePanfleto == sePanfleto &&
      other.whatsapp == whatsapp &&
      other.whatsappMensagem == whatsappMensagem;

  @override
  int get hashCode => Object.hash(
    nome,
    endereco,
    fusoHorario,
    sePanfleto,
    whatsapp,
    whatsappMensagem,
  );

  @override
  String toString() =>
      'FilialRequest(nome: $nome, endereco: $endereco, sePanfleto: $sePanfleto, '
      'whatsapp: $whatsapp, whatsappMensagem: $whatsappMensagem)';
}
