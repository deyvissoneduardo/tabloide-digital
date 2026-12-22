import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tabloide_core/tabloide_core.dart';
import 'package:tabloide_web/src/features/filiais/widgets/secao_filiais.dart';
import 'package:tabloide_web/src/features/home/widgets/resumo_inicio.dart';
import 'package:tabloide_web/src/features/links/widgets/secao_qr_codes.dart';
import 'package:tabloide_web/src/features/pagina/pagina_controller.dart';
import 'package:tabloide_web/src/features/pagina/widgets/secao_pagina.dart';
import 'package:tabloide_web/src/features/panfletos/widgets/secao_panfletos.dart';
import 'package:tabloide_web/src/features/perfil/perfil_screen.dart';
import 'package:tabloide_web/src/features/produtos/widgets/secao_produtos.dart';
import 'package:tabloide_web/src/features/suporte/suporte_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<HomeController>().carregarFuncionalidades();
    });
  }

  Future<bool> _podeSairDaPagina(BuildContext context) async {
    final home = context.read<HomeController>();
    final pagina = context.read<PaginaController>();
    if (home.secao != SecaoPainel.pagina || !pagina.temMudancas) return true;
    final descartar = await confirmar(
      context,
      titulo: 'Descartar as mudanças?',
      mensagem: 'As mudanças ainda não foram publicadas.',
      rotuloConfirmar: 'Descartar',
      rotuloCancelar: 'Continuar editando',
    );
    if (descartar) pagina.descartar();
    return descartar;
  }

  Future<void> _abrirPerfil(BuildContext context) async {
    final navegador = Navigator.of(context);
    if (!await _podeSairDaPagina(context)) return;
    await navegador.push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: 'perfil'),
        builder: (_) => const PerfilScreen(),
      ),
    );
  }

  Future<void> _abrirSuporte(BuildContext context) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: 'suporte'),
          builder: (_) => const SuporteScreen(),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HomeController>();
    final secoes = controller.secoes;
    final classe = ClasseTamanho.de(context);
    final conteudo = switch (controller.secao) {
      SecaoPainel.inicio => const ResumoInicio(),
      SecaoPainel.filiais => const SecaoFiliais(),
      SecaoPainel.panfletos => const SecaoPanfletos(),
      SecaoPainel.produtos => const SecaoProdutos(),
      SecaoPainel.pagina => const SecaoPagina(),
      SecaoPainel.qrCodes => const SecaoQrCodes(),
    };

    if (classe == ClasseTamanho.compacto) {
      return Scaffold(
        appBar: AppBar(
          title: const AppMarcaCabecalho(),
          actions: [
            IconButton(
              tooltip: 'Suporte',
              icon: const Icon(Icons.help_outline),
              onPressed: () => _abrirSuporte(context),
            ),
            IconButton(
              tooltip: 'Perfil',
              icon: const Icon(Icons.person_outline),
              onPressed: () => _abrirPerfil(context),
            ),
          ],
        ),
        body: conteudo,
        bottomNavigationBar: NavigationBar(
          selectedIndex: secoes.indexOf(controller.secao),
          onDestinationSelected: _selecionar(context, secoes),
          destinations: [
            for (final s in secoes)
              NavigationDestination(
                icon: Icon(s.icone),
                selectedIcon: Icon(s.iconeSelecionado),
                label: s.titulo,
              ),
          ],
        ),
      );
    }

    final expandido = classe == ClasseTamanho.expandido;
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: expandido,
            labelType: expandido
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppEspacamentos.md),
              child: expandido
                  ? const SizedBox(
                      width: AppLayout.larguraMenuLateral,
                      child: AppMarcaCabecalho(),
                    )
                  : const MarcaLogo(altura: AppIcones.destaque),
            ),
            trailingAtBottom: true,
            trailing: Padding(
              padding: const EdgeInsets.only(bottom: AppEspacamentos.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: expandido
                    ? [
                        TextButton.icon(
                          onPressed: () => _abrirSuporte(context),
                          icon: const Icon(Icons.help_outline),
                          label: const Text('Suporte'),
                        ),
                        TextButton.icon(
                          onPressed: () => _abrirPerfil(context),
                          icon: const Icon(Icons.person_outline),
                          label: const Text('Perfil'),
                        ),
                      ]
                    : [
                        IconButton(
                          tooltip: 'Suporte',
                          icon: const Icon(Icons.help_outline),
                          onPressed: () => _abrirSuporte(context),
                        ),
                        IconButton(
                          tooltip: 'Perfil',
                          icon: const Icon(Icons.person_outline),
                          onPressed: () => _abrirPerfil(context),
                        ),
                      ],
              ),
            ),
            selectedIndex: secoes.indexOf(controller.secao),
            onDestinationSelected: _selecionar(context, secoes),
            destinations: [
              for (final s in secoes)
                NavigationRailDestination(
                  icon: Icon(s.icone),
                  selectedIcon: Icon(s.iconeSelecionado),
                  label: Text(s.titulo),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppLayout.larguraMaximaConteudo,
                ),
                child: conteudo,
              ),
            ),
          ),
        ],
      ),
    );
  }

  ValueChanged<int> _selecionar(
    BuildContext context,
    List<SecaoPainel> secoes,
  ) => (i) async {
    final home = context.read<HomeController>();
    final analytics = context.read<Analytics>();
    final destino = secoes[i];
    if (destino != SecaoPainel.pagina && !await _podeSairDaPagina(context)) {
      return;
    }
    if (destino == home.secao) return;
    home.selecionar(destino);
    await analytics.registrarTela('home_${destino.name}');
  };
}
