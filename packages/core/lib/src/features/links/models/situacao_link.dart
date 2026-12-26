/// Situação do item de um link. `noAr` não tem rótulo na lista.
enum SituacaoLink {
  noAr('NO_AR', null),

  agendado('AGENDADO', 'Agendado'),

  vencido('VENCIDO', 'Vencido'),

  excluido('EXCLUIDO', 'Excluído'),

  semOfertas('SEM_OFERTAS', 'Sem ofertas');

  const SituacaoLink(this.codigo, this.rotulo);

  final String codigo;

  final String? rotulo;

  static SituacaoLink? doCodigo(String codigo) =>
      values.where((s) => s.codigo == codigo).firstOrNull;
}
