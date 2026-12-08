enum TipoErroApi {
  /// Resposta 5xx do servidor.
  servidor('servidor'),

  /// Sem conexão ou timeout.
  semConexao('sem_conexao'),

  /// Qualquer outra falha da chamada (certificado, erro desconhecido do Dio…).
  inesperado('inesperado');

  const TipoErroApi(this.nome);

  final String nome;
}

final _segmentoVariavel = RegExp(
  r'^(\d+|[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})$',
);

/// Erro de uma chamada à API, sem dado pessoal: nunca leva corpo do request,
/// headers, token nem query string. Ids e números do caminho viram `:id`.
final class ErroApi implements Exception {
  ErroApi({
    required this.tipo,
    required this.metodo,
    required String caminho,
    this.status,
    this.codigo,
  }) : caminho = normalizarCaminho(caminho);

  final TipoErroApi tipo;

  final String metodo;

  final String caminho;

  final int? status;

  final String? codigo;

  static String normalizarCaminho(String caminho) => [
    for (final segmento in Uri.parse(caminho).path.split('/'))
      _segmentoVariavel.hasMatch(segmento) ? ':id' : segmento,
  ].join('/');

  /// Só `String` e `num`: o formato que o Firebase aceita.
  Map<String, Object> get dados => {
    'tipo': tipo.nome,
    'metodo': metodo,
    'caminho': caminho,
    'status': ?status,
    'codigo': ?codigo,
  };

  @override
  String toString() =>
      'ErroApi(${tipo.nome}) $metodo $caminho'
      '${status == null ? '' : ' $status'}'
      '${codigo == null ? '' : ' $codigo'}';
}
