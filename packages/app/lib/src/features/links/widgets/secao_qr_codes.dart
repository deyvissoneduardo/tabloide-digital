import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tabloide_app/src/features/filiais/filiais_controller.dart';
import 'package:tabloide_app/src/features/links/link_item_screen.dart';
import 'package:tabloide_app/src/features/links/qr_codes_controller.dart';
import 'package:tabloide_app/src/features/links/qr_codes_estado.dart';
import 'package:tabloide_core/tabloide_core.dart';

class SecaoQrCodes extends StatefulWidget {
  const SecaoQrCodes({super.key});

  @override
  State<SecaoQrCodes> createState() => _SecaoQrCodesState();
}

class _SecaoQrCodesState extends State<SecaoQrCodes> {
  final _busca = TextEditingController();
  String? _filialPedida;

  @override
  void initState() {
    super.initState();
    _filialPedida = context.read<FiliaisController>().emUso?.id;
    WidgetsBinding.instance.addPostFrameCallback((_) => _carregar());
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    if (!mounted) return;
    final filial = context.read<FiliaisController>().emUso;
    if (filial == null) return;
    _filialPedida = filial.id;
    _busca.clear();
    final controller = context.read<QrCodesController>();
    await controller.abrir(filial.id);
    if (!mounted) return;
    switch (controller.estado) {
      case QrCodesCarregados(:final filial):
        _atualizarFilial(ativo: filial.ativo);
      case QrCodesComFalha(:final falha) when _naoLiberada(falha):
        await _avisarFalha(falha);
      case _:
        break;
    }
  }

  bool _naoLiberada(Falha falha) => switch (falha) {
    FalhaApi(codigo: FuncionalidadesResponse.codigoNaoLiberada) => true,
    _ => false,
  };

  /// O Início e a tela do link leem a situação pela lista de filiais.
  void _atualizarFilial({required bool ativo}) {
    final filiais = context.read<FiliaisController>();
    final filial = filiais.emUso;
    if (filial == null || filial.qrCodeAtivo == ativo) return;
    filiais.salva(filial.comQrCodeAtivo(qrCodeAtivo: ativo));
  }

  Future<void> _avisarFalha(Falha falha) async {
    mostrarAviso(context, falha.mensagem, tipo: TipoAviso.erro);
    if (!_naoLiberada(falha)) return;
    final home = context.read<HomeController>();
    final filiais = context.read<FiliaisController>();
    final controller = context.read<QrCodesController>();
    await home.carregarFuncionalidades();
    if (home.secoes.contains(SecaoPainel.qrCodes)) {
      await controller.recarregar();
      return;
    }
    // RN82: sem liberação, o desligamento da filial é ignorado.
    for (final filial in filiais.filiais.where((f) => !f.qrCodeAtivo)) {
      filiais.salva(filial.comQrCodeAtivo(qrCodeAtivo: true));
    }
  }

  Future<void> _mudarFilial({required bool ativo}) async {
    if (!ativo) {
      final confirmou = await confirmar(
        context,
        titulo: 'Tirar a página da filial do ar?',
        mensagem: "Quem ler qualquer QR Code desta filial, inclusive os de produtos e categorias, vai ver 'Página não encontrada'.",
        rotuloConfirmar: 'Tirar do ar',
      );
      if (!confirmou || !mounted) return;
    }
    final falha = await context.read<QrCodesController>().definirFilial(
      ativo: ativo,
    );
    if (!mounted) return;
    if (falha != null) return _avisarFalha(falha);
    _atualizarFilial(ativo: ativo);
    mostrarAviso(
      context,
      ativo
          ? 'A página da filial voltou ao ar.'
          : 'A página da filial saiu do ar.',
    );
  }

  Future<void> _mudarTodos(String nomeFilial, {required bool ativo}) async {
    final confirmou = await confirmar(
      context,
      titulo:
          '${ativo ? 'Ativar' : 'Desativar'} todos os QR Codes da filial $nomeFilial?',
      mensagem: ativo
          ? 'Os que você desligou um a um também voltam.'
          : 'A página da filial também sai do ar.',
      rotuloConfirmar: ativo ? 'Ativar todos' : 'Desativar todos',
    );
    if (!confirmou || !mounted) return;
    final falha = await context.read<QrCodesController>().definirTodos(
      ativo: ativo,
    );
    if (!mounted) return;
    if (falha != null) return _avisarFalha(falha);
    _atualizarFilial(ativo: ativo);
    mostrarAviso(
      context,
      ativo ? 'QR Codes ativados.' : 'QR Codes desativados.',
    );
  }

  Future<void> _mudarItem(
    LinkFilialItemResponse item, {
    required bool ativo,
  }) async {
    final controller = context.read<QrCodesController>();
    final falha = await controller.definirItem(item, ativo: ativo);
    if (!mounted) return;
    if (falha != null) return _avisarFalha(falha);
    final filialNoAr = switch (controller.estado) {
      QrCodesCarregados(:final filial) => filial.ativo,
      _ => true,
    };
    mostrarAviso(context, switch (ativo) {
      true => 'QR Code ativado.',
      false when filialNoAr => 'O QR Code agora abre a página da filial.',
      false => 'Link desligado. A página da filial está fora do ar.',
    });
  }

  Future<void> _carregarMais() async {
    final falha = await context.read<QrCodesController>().carregarMais();
    if (falha == null || !mounted) return;
    await _avisarFalha(falha);
  }

  Future<void> _abrir(String filialId, LinkFilialItemResponse item) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: 'link_item'),
          builder: (_) => LinkItemScreen(
            filialId: filialId,
            item: ItemDoLink.daLista(item),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final filial = context.watch<FiliaisController>().emUso;
    final controller = context.watch<QrCodesController>();
    final tema = Theme.of(context);
    if (filial == null) {
      return const EstadoVazio(
        icone: Icons.storefront_outlined,
        titulo: 'Escolha uma filial',
        mensagem: 'Cada filial tem os próprios QR Codes. Escolha a filial em uso na aba Filiais.',
      );
    }
    if (controller.filialId != filial.id) {
      if (_filialPedida != filial.id) {
        _filialPedida = filial.id;
        WidgetsBinding.instance.addPostFrameCallback((_) => _carregar());
      }
      return const EsqueletoLista();
    }
    return switch (controller.estado) {
      QrCodesCarregando() => const EsqueletoLista(),
      QrCodesComFalha(:final falha) => EstadoFalha(
        mensagem: falha.mensagem,
        aoTentarDeNovo: controller.recarregar,
      ),
      QrCodesCarregados(
        filial: final qrCodeFilial,
        :final itens,
        :final temMais,
      ) =>
        ListView(
          padding: const EdgeInsets.all(AppEspacamentos.md),
          children: [
            Text(
              'QR Codes · Filial ${filial.nome}',
              style: tema.textTheme.titleMedium,
            ),
            const SizedBox(height: AppEspacamentos.sm),
            AppCartaoQrCodeFilial(
              ativo: qrCodeFilial.ativo,
              aoMudar: controller.alterandoFilial || controller.lote != null
                  ? null
                  : (ativo) => _mudarFilial(ativo: ativo),
            ),
            const SizedBox(height: AppEspacamentos.sm),
            Wrap(
              spacing: AppEspacamentos.sm,
              runSpacing: AppEspacamentos.sm,
              children: [
                for (final ativo in const [true, false])
                  OutlinedButton(
                    onPressed: controller.ocupado
                        ? null
                        : () => _mudarTodos(filial.nome, ativo: ativo),
                    child: controller.lote == ativo
                        ? SizedBox.square(
                            dimension: AppIcones.pequeno,
                            child: CircularProgressIndicator(
                              semanticsLabel: ativo
                                  ? 'Ativando'
                                  : 'Desativando',
                            ),
                          )
                        : Text(ativo ? 'Ativar todos' : 'Desativar todos'),
                  ),
              ],
            ),
            if (itens.isNotEmpty || controller.busca.isNotEmpty) ...[
              const SizedBox(height: AppEspacamentos.md),
              AppCampoTexto(
                controller: _busca,
                rotulo: 'Buscar por nome',
                icone: Icons.qr_code_2,
                acao: TextInputAction.search,
                autocorrecao: false,
                aoEnviar: controller.buscar,
                aoMudar: (texto) {
                  if (texto.isEmpty) controller.buscar('');
                },
                sufixo: IconButton(
                  tooltip: 'Buscar',
                  icon: const Icon(Icons.search),
                  onPressed: () => controller.buscar(_busca.text),
                ),
              ),
            ],
            const SizedBox(height: AppEspacamentos.md),
            if (controller.buscando)
              const Esqueleto(altura: AppLayout.ladoQrCode)
            else if (itens.isEmpty)
              EstadoVazio(
                icone: SecaoPainel.qrCodes.iconeSelecionado,
                titulo: controller.busca.isEmpty
                    ? 'Nenhum QR Code de produto ou categoria.'
                    : 'Nenhum QR Code com "${controller.busca}".',
                mensagem: controller.busca.isEmpty
                    ? 'Ligue a opção no cadastro do item.'
                    : null,
              )
            else ...[
              for (final (tipo, titulo) in const [
                (TipoLink.categoria, 'Categorias'),
                (TipoLink.produto, 'Produtos'),
              ])
                if (itens.any((item) => item.tipo == tipo)) ...[
                  Text(titulo, style: tema.textTheme.titleMedium),
                  const SizedBox(height: AppEspacamentos.sm),
                  for (final item in itens.where((item) => item.tipo == tipo))
                    AppLinhaQrCode(
                      key: ValueKey(item.codigo),
                      item: item,
                      aoTocar: item.ativo
                          ? () => _abrir(filial.id, item)
                          : null,
                      aoMudar:
                          controller.lote != null ||
                              controller.alterando(item.codigo)
                          ? null
                          : (ativo) => _mudarItem(item, ativo: ativo),
                    ),
                  const SizedBox(height: AppEspacamentos.md),
                ],
              if (temMais)
                Center(
                  child: OutlinedButton(
                    onPressed: controller.carregandoMais ? null : _carregarMais,
                    child: controller.carregandoMais
                        ? const SizedBox.square(
                            dimension: AppIcones.pequeno,
                            child: CircularProgressIndicator(
                              semanticsLabel: 'Carregando mais',
                            ),
                          )
                        : const Text('Carregar mais'),
                  ),
                ),
            ],
          ],
        ),
    };
  }
}
