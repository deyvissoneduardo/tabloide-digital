import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tabloide_web/src/features/filiais/filiais_controller.dart';
import 'package:tabloide_web/src/features/home/plataforma/link_service_web.dart';
import 'package:tabloide_web/src/features/pagina/pagina_controller.dart';
import 'package:tabloide_core/tabloide_core.dart';

class PreviaPagina extends StatelessWidget {
  const PreviaPagina({super.key, required this.dados});

  final DadosPagina dados;

  Future<void> _abrirPdf(BuildContext context, String url) async {
    final abriu = await context.read<LinkServiceWeb>().abrir(url);
    if (abriu || !context.mounted) return;
    mostrarAviso(context, 'Não conseguimos abrir o PDF.', tipo: TipoAviso.erro);
  }

  Future<void> _abrirWhatsapp(BuildContext context, String url) async {
    final abriu = await context.read<LinkServiceWeb>().abrir(url);
    if (abriu || !context.mounted) return;
    mostrarAviso(
      context,
      'Não conseguimos abrir o WhatsApp.',
      tipo: TipoAviso.erro,
    );
  }

  Future<void> _abrirLojaApp(BuildContext context, String url) async {
    final abriu = await context.read<LinkServiceWeb>().abrir(url);
    if (abriu || !context.mounted) return;
    mostrarAviso(
      context,
      'Não conseguimos abrir a loja de aplicativos.',
      tipo: TipoAviso.erro,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PaginaController>();
    final aparencia = controller.aparenciaEmEdicao;
    final panfleto = dados.panfletoVigente;
    final filial = context.watch<FiliaisController>().emUso;
    final link = switch (filial?.whatsapp) {
      final numero? => linkWhatsapp(
        numero,
        filial?.whatsappMensagem ?? mensagemWhatsappPadrao,
      ),
      null => null,
    };
    return AppPreviaRolavel(
      aoAbrirWhatsapp: link == null
          ? null
          : () => _abrirWhatsapp(context, link),
      previa: AppPreviaPagina(
        dados: dados,
        categorias: controller.emEdicao,
        configuracao: aparencia.configuracao,
        bytesLogoBanner: aparencia.bytesLogo,
        bytesFotoBanner: aparencia.bytesFoto,
        aoAbrirPdf: panfleto == null
            ? null
            : () => _abrirPdf(context, panfleto.urlArquivo),
        aoAbrirLojaApp: (url) => _abrirLojaApp(context, url),
        comBotaoWhatsapp: link != null,
      ),
    );
  }
}
