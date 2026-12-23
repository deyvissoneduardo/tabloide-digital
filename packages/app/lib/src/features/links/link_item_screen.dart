import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tabloide_app/src/features/filiais/filiais_controller.dart';
import 'package:tabloide_app/src/features/home/plataforma/link_service_app.dart';
import 'package:tabloide_app/src/features/links/link_item_controller.dart';
import 'package:tabloide_app/src/features/links/plataforma/arquivo_service_app.dart';
import 'package:tabloide_app/src/features/links/widgets/escolha_destino_arquivo.dart';
import 'package:tabloide_core/tabloide_core.dart';

class LinkItemScreen extends StatefulWidget {
  const LinkItemScreen({super.key, required this.filialId, required this.item});

  final String filialId;

  final ItemDoLink item;

  @override
  State<LinkItemScreen> createState() => _LinkItemScreenState();
}

class _LinkItemScreenState extends State<LinkItemScreen> {
  bool _incluirPreco = false;

  String get _url => widget.item.link.url;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<LinkItemController>().abrir(
        widget.filialId,
        widget.item.link.codigo,
      );
    });
  }

  void _avisarErro(String mensagem) =>
      mostrarAviso(context, mensagem, tipo: TipoAviso.erro);

  Future<void> _abrir() async {
    final abriu = await context.read<LinkServiceApp>().abrir(
      urlAbertaPeloPainel(_url),
    );
    if (abriu || !mounted) return;
    _avisarErro('Não conseguimos abrir a página.');
  }

  Future<void> _copiar() async {
    await context.read<LinkServiceApp>().copiar(_url);
    if (!mounted) return;
    mostrarAviso(context, 'Link copiado');
  }

  Future<void> _compartilhar(String nomeFilial) async {
    final ResultadoCompartilhar resultado;
    try {
      resultado = await context.read<LinkServiceApp>().compartilhar(
        'Confira ${widget.item.nome} - $nomeFilial: $_url',
        _url,
      );
    } on Exception {
      if (!mounted) return;
      _avisarErro('Não conseguimos compartilhar o link.');
      return;
    }
    if (resultado == ResultadoCompartilhar.copiado && mounted) {
      mostrarAviso(context, 'Link copiado');
    }
  }

  Future<void> _baixar(DownloadLink download) async {
    final resultado = await context.read<LinkItemController>().baixar(
      widget.filialId,
      widget.item,
      download,
      comPreco: _incluirPreco,
    );
    if (!mounted) return;
    switch (resultado) {
      case Failure(:final falha):
        _avisarErro(falha.mensagem);
      case Success(:final valor):
        await _entregar(valor);
    }
  }

  Future<void> _entregar(ArquivoLink arquivo) async {
    final service = context.read<ArquivoServiceApp>();
    final destino = await showModalBottomSheet<DestinoArquivo>(
      context: context,
      showDragHandle: true,
      builder: (_) => const EscolhaDestinoArquivo(),
    );
    try {
      switch (destino) {
        case DestinoArquivo.salvar:
          if (await service.salvar(arquivo) && mounted) {
            mostrarAviso(context, 'Arquivo salvo.');
          }
        case DestinoArquivo.compartilhar:
          await service.compartilhar(arquivo);
        case null:
          break;
      }
    } on Exception {
      if (!mounted) return;
      _avisarErro('Não conseguimos salvar o arquivo. Tente de novo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LinkItemController>();
    final filial = context
        .watch<FiliaisController>()
        .filiais
        .where((f) => f.id == widget.filialId)
        .firstOrNull;
    final nomeFilial = filial?.nome ?? '';
    final pronto = controller.codigo == widget.item.link.codigo;
    return Scaffold(
      appBar: AppBar(title: const Text('Link e QR Code')),
      body: AppPainelLinkItem(
        item: widget.item,
        nomeFilial: nomeFilial,
        filialNoAr: filial?.qrCodeAtivo ?? true,
        contaAtiva: !pronto || controller.contaAtiva,
        qrCode: pronto ? controller.qrCode : null,
        qrCodeFalhou: pronto && controller.qrCodeFalhou,
        baixando: pronto ? controller.baixando : null,
        incluirPreco: _incluirPreco,
        aoMudarPreco: (valor) => setState(() => _incluirPreco = valor),
        aoAbrir: _abrir,
        aoCopiar: _copiar,
        aoCompartilhar: () => _compartilhar(nomeFilial),
        aoBaixar: _baixar,
      ),
    );
  }
}
