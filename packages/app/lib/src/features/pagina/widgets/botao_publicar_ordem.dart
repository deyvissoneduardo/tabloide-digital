import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tabloide_app/src/features/pagina/pagina_controller.dart';
import 'package:tabloide_core/tabloide_core.dart';

class BotaoPublicarOrdem extends StatelessWidget {
  const BotaoPublicarOrdem({super.key});

  Future<void> _publicar(BuildContext context) async {
    // Quando a falha recarrega a página, este botão sai da tela antes do aviso;
    // o contexto do Navigator continua valendo.
    final tela = Navigator.of(context).context;
    final resultado = await context.read<PaginaController>().publicar();
    if (!tela.mounted) return;
    switch (resultado) {
      case Success():
        mostrarAviso(tela, 'Página publicada. Ela atualiza em até 1 minuto.');
      case Failure(:final falha):
        mostrarAviso(tela, falha.mensagem, tipo: TipoAviso.erro);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PaginaController>();
    return AppBotaoPrincipal(
      rotulo: 'Publicar',
      rotuloCarregando: 'Publicando',
      carregando: controller.publicando,
      aoPressionar: controller.podePublicar ? () => _publicar(context) : null,
    );
  }
}
