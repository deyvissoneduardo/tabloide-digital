final class CategoriaRequest {
  const CategoriaRequest({required this.nome, this.linkAtivo});

  final String nome;

  /// `null` = não envia: mantém como está (RN73).
  final bool? linkAtivo;

  Map<String, Object> toJson() => {
    'nome': nome.trim(),
    'linkAtivo': ?linkAtivo,
  };

  @override
  bool operator ==(Object other) =>
      other is CategoriaRequest &&
      other.nome == nome &&
      other.linkAtivo == linkAtivo;

  @override
  int get hashCode => Object.hash(nome, linkAtivo);

  @override
  String toString() => 'CategoriaRequest($nome)';
}
