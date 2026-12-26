final class FuncionalidadesResponse {
  const FuncionalidadesResponse({
    this.linkProduto = false,
    this.linkCategoria = false,
  });

  factory FuncionalidadesResponse.fromJson(Object? json) => switch (json) {
    final Map<dynamic, dynamic> mapa => FuncionalidadesResponse(
      linkProduto: mapa['linkProduto'] == true,
      linkCategoria: mapa['linkCategoria'] == true,
    ),
    _ => throw const FormatException(
      'Funcionalidades fora do formato esperado',
    ),
  };

  /// Código do 403 quando a função não está liberada para o lojista.
  static const codigoNaoLiberada = 'FUNCIONALIDADE_NAO_LIBERADA';

  final bool linkProduto;

  final bool linkCategoria;

  bool get algumLink => linkProduto || linkCategoria;

  @override
  bool operator ==(Object other) =>
      other is FuncionalidadesResponse &&
      other.linkProduto == linkProduto &&
      other.linkCategoria == linkCategoria;

  @override
  int get hashCode => Object.hash(linkProduto, linkCategoria);

  @override
  String toString() =>
      'FuncionalidadesResponse(linkProduto: $linkProduto, '
      'linkCategoria: $linkCategoria)';
}
