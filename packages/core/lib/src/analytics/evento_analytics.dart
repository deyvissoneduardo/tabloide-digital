enum EventoAnalytics {
  login('login'),

  logout('logout'),

  cadastro('sign_up'),

  filialSalva('filial_salva'),

  filialSelecionada('filial_selecionada'),

  panfletoSalvo('panfleto_salvo'),

  produtoSalvo('produto_salvo'),

  categoriaSalva('categoria_salva'),

  paginaPublicada('pagina_publicada'),

  linkCompartilhado('link_compartilhado'),

  linkAberto('link_aberto'),

  acessosFiltro('acessos_filtro'),

  erroApi('erro_api');

  const EventoAnalytics(this.nome);

  final String nome;
}

enum ModoFormulario {
  criar,

  editar;

  static ModoFormulario de({required bool editando}) =>
      editando ? editar : criar;
}
