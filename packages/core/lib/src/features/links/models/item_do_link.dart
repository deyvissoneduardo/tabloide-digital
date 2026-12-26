import 'package:tabloide_core/src/features/links/models/situacao_link.dart';
import 'package:tabloide_core/src/features/links/models/tipo_link.dart';
import 'package:tabloide_core/src/features/vigencia/models/data_dia.dart';
import 'package:tabloide_core/src/features/vigencia/models/situacao_vigencia.dart';
import 'package:tabloide_core/src/responses/categoria_response.dart';
import 'package:tabloide_core/src/responses/link_item_response.dart';
import 'package:tabloide_core/src/responses/links_filial_response.dart';
import 'package:tabloide_core/src/responses/produto_response.dart';

/// Produto ou categoria mostrado na tela "Link e QR Code".
final class ItemDoLink {
  const ItemDoLink({
    required this.tipo,
    required this.nome,
    required this.link,
    required this.situacao,
    this.dataInicio,
  });

  factory ItemDoLink.produto(ProdutoResponse produto, LinkItemResponse link) =>
      ItemDoLink(
        tipo: TipoLink.produto,
        nome: produto.nome,
        link: link,
        situacao: switch (produto.vigencia.situacao) {
          SituacaoVigencia.vigente => SituacaoLink.noAr,
          SituacaoVigencia.agendado => SituacaoLink.agendado,
          SituacaoVigencia.vencido => SituacaoLink.vencido,
        },
        dataInicio: produto.vigencia.dataInicio,
      );

  factory ItemDoLink.categoria(
    CategoriaResponse categoria,
    LinkItemResponse link,
  ) => ItemDoLink(
    tipo: TipoLink.categoria,
    nome: categoria.nome,
    link: link,
    situacao: categoria.produtos.vigentes > 0
        ? SituacaoLink.noAr
        : SituacaoLink.semOfertas,
  );

  factory ItemDoLink.daLista(LinkFilialItemResponse item) => ItemDoLink(
    tipo: item.tipo,
    nome: item.nome,
    link: LinkItemResponse(
      codigo: item.codigo,
      url: item.url,
      acessos: item.acessos,
    ),
    situacao: item.situacao,
  );

  final TipoLink tipo;

  final String nome;

  final LinkItemResponse link;

  final SituacaoLink situacao;

  /// Só vem do cadastro: a lista de QR Codes não traz a data.
  final DateTime? dataInicio;

  bool get podeIncluirPreco => tipo == TipoLink.produto;

  /// A API recusa a etiqueta de produto vencido e de item excluído.
  bool get podeBaixarEtiqueta =>
      situacao != SituacaoLink.vencido && situacao != SituacaoLink.excluido;

  String? get aviso => switch ((tipo, situacao, dataInicio)) {
    (TipoLink.produto, SituacaoLink.agendado, final inicio?) =>
      'Este produto entra no ar em ${DataDia.curta(inicio)}. '
          'Até lá, o link mostra as ofertas da filial.',
    (TipoLink.produto, SituacaoLink.agendado, null) =>
      'Este produto ainda não entrou no ar. '
          'Até lá, o link mostra as ofertas da filial.',
    (TipoLink.produto, SituacaoLink.vencido || SituacaoLink.excluido, _) =>
      'Esta oferta terminou. O link mostra as ofertas da filial.',
    (TipoLink.categoria, SituacaoLink.semOfertas, _) =>
      'Esta categoria está sem ofertas no momento. '
          'O link mostra as outras ofertas da filial.',
    (TipoLink.categoria, SituacaoLink.excluido, _) =>
      'Esta categoria foi excluída. O link mostra as ofertas da filial.',
    _ => null,
  };
}
