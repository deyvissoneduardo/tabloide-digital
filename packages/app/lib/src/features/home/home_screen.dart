import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tabloide_app/src/features/filiais/widgets/secao_filiais.dart';
import 'package:tabloide_app/src/features/home/widgets/resumo_inicio.dart';
import 'package:tabloide_app/src/features/links/widgets/secao_qr_codes.dart';
import 'package:tabloide_app/src/features/pagina/pagina_controller.dart';
import 'package:tabloide_app/src/features/pagina/widgets/secao_pagina.dart';
import 'package:tabloide_app/src/features/panfletos/widgets/secao_panfletos.dart';
import 'package:tabloide_app/src/features/perfil/perfil_screen.dart';
import 'package:tabloide_app/src/features/produtos/widgets/secao_produtos.dart';
import 'package:tabloide_app/src/features/suporte/suporte_screen.dart';
import 'package:tabloide_core/tabloide_core.dart';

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

  Future<void> _selecionar(BuildContext context, SecaoPainel destino) async {
    final home = context.read<HomeController>();
    final analytics = context.read<Analytics>();
    if (destino != SecaoPainel.pagina && !await _podeSairDaPagina(context)) {
      return;
    }
    if (destino == home.secao) return;
    home.selecionar(destino);
    await analytics.registrarTela('home_${destino.name}');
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
    final HomeController(:secao, :secoes) = context.watch<HomeController>();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppEspacamentos.md,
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
      body: switch (secao) {
        SecaoPainel.inicio => const ResumoInicio(),
        SecaoPainel.filiais => const SecaoFiliais(),
        SecaoPainel.panfletos => const SecaoPanfletos(),
        SecaoPainel.produtos => const SecaoProdutos(),
        SecaoPainel.pagina => const SecaoPagina(),
        SecaoPainel.qrCodes => const SecaoQrCodes(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: secoes.indexOf(secao),
        onDestinationSelected: (i) => _selecionar(context, secoes[i]),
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
}
