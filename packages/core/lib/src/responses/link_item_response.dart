final class LinkItemResponse {
  const LinkItemResponse({
    required this.codigo,
    required this.url,
    required this.acessos,
  });

  factory LinkItemResponse.fromJson(Object? json) => switch (json) {
    {
      'codigo': final String codigo,
      'url': final String url,
      'acessos': final int acessos,
    } =>
      LinkItemResponse(codigo: codigo, url: url, acessos: acessos),
    _ => throw const FormatException('Link fora do formato esperado'),
  };

  /// `null` = sem link (também na API que ainda não manda o campo).
  static LinkItemResponse? opcional(Object? json) =>
      json == null ? null : LinkItemResponse.fromJson(json);

  final String codigo;

  final String url;

  final int acessos;

  @override
  bool operator ==(Object other) =>
      other is LinkItemResponse &&
      other.codigo == codigo &&
      other.url == url &&
      other.acessos == acessos;

  @override
  int get hashCode => Object.hash(codigo, url, acessos);

  @override
  String toString() => 'LinkItemResponse($codigo, acessos: $acessos)';
}
