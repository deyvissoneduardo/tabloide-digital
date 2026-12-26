enum TipoLink {
  produto('PRODUTO'),

  categoria('CATEGORIA');

  const TipoLink(this.codigo);

  final String codigo;

  static TipoLink? doCodigo(String codigo) =>
      values.where((t) => t.codigo == codigo).firstOrNull;
}
