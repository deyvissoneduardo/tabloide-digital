import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:tabloide_app/src/features/filiais/filiais_controller.dart';
import 'package:tabloide_app/src/features/filiais/filial_form_controller.dart';
import 'package:tabloide_app/src/features/filiais/filial_form_estado.dart';
import 'package:tabloide_app/src/features/filiais/widgets/seletor_uf.dart';
import 'package:tabloide_app/src/features/home/home_screen.dart';
import 'package:tabloide_core/tabloide_core.dart';
import 'package:validatorless/validatorless.dart';

final _naoDigito = RegExp(r'\D');

/// Opcional; preenchido, segue a regra da API (`normalizarWhatsappBr`).
String? _validarWhatsapp(String? valor) {
  final digitos = (valor ?? '').replaceAll(_naoDigito, '');
  if (digitos.isEmpty) return null;
  final valido =
      (digitos.length == 10 || digitos.length == 11) &&
      digitos[0] != '0' &&
      digitos[1] != '0' &&
      (digitos.length == 10 || digitos[2] == '9');
  return valido ? null : 'Informe um WhatsApp válido com DDD.';
}

class FilialFormScreen extends StatefulWidget {
  const FilialFormScreen({super.key, this.filial, this.obrigatoria = false});

  final FilialResponse? filial;

  final bool obrigatoria;

  @override
  State<FilialFormScreen> createState() => _FilialFormScreenState();
}

class _FilialFormScreenState extends State<FilialFormScreen> {
  final _formulario = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.filial?.nome);
  late final _cep = TextEditingController(
    text: switch (widget.filial?.endereco.cep) {
      final cep? when cep.length == 8 => UtilBrasilFields.obterCep(
        cep,
        ponto: false,
      ),
      final cep => cep,
    },
  );
  late final _logradouro = TextEditingController(
    text: widget.filial?.endereco.logradouro,
  );
  late final _numero = TextEditingController(
    text: widget.filial?.endereco.numero,
  );
  late final _complemento = TextEditingController(
    text: widget.filial?.endereco.complemento,
  );
  late final _bairro = TextEditingController(
    text: widget.filial?.endereco.bairro,
  );
  late final _cidade = TextEditingController(
    text: widget.filial?.endereco.cidade,
  );
  late final _uf = TextEditingController(text: widget.filial?.endereco.uf);
  late bool _sePanfleto = widget.filial?.sePanfleto ?? false;
  late final _whatsapp = TextEditingController(
    text: whatsappParaCampo(widget.filial?.whatsapp),
  );
  late final _mensagem = TextEditingController(
    text: widget.filial?.whatsappMensagem ?? mensagemWhatsappPadrao,
  );
  late bool _comWhatsapp = _whatsapp.text.isNotEmpty;
  String? _cepBuscado;

  late final FilialFormController _controller;

  @override
  void initState() {
    super.initState();
    _controller = context.read<FilialFormController>();
  }

  @override
  void dispose() {
    _controller.reiniciar();
    for (final campo in [
      _nome,
      _cep,
      _logradouro,
      _numero,
      _complemento,
      _bairro,
      _cidade,
      _whatsapp,
      _mensagem,
      _uf,
    ]) {
      campo.dispose();
    }
    super.dispose();
  }

  Future<void> _aoMudarCep(String valor) async {
    _controller.limparErroDoCampo('cep');
    final digitos = valor.replaceAll(RegExp(r'\D'), '');
    if (digitos.length != 8) {
      _cepBuscado = null;
      return;
    }
    if (digitos == _cepBuscado) return;
    _cepBuscado = digitos;
    final resultado = await _controller.buscarCep(digitos);
    if (!mounted || _cep.text.replaceAll(RegExp(r'\D'), '') != digitos) return;
    switch (resultado) {
      case Success(:final valor):
        _preencher(valor);
      case Failure(falha: FalhaApi(codigo: 'CEP_NAO_ENCONTRADO')):
        break;
      case Failure():
        mostrarAviso(
          context,
          'Não conseguimos buscar o CEP agora. Preencha o endereço à mão.',
          tipo: TipoAviso.alerta,
          titulo: 'CEP indisponível',
        );
    }
  }

  void _preencher(CepResponse endereco) {
    setState(() {
      for (final (campo, texto, valor) in [
        ('logradouro', _logradouro, endereco.logradouro),
        ('bairro', _bairro, endereco.bairro),
        ('cidade', _cidade, endereco.cidade),
      ]) {
        if (valor.isEmpty) continue;
        texto.text = valor;
        _controller.limparErroDoCampo(campo);
      }
      if (Uf.daSigla(endereco.uf) case final uf?) {
        _uf.text = uf.sigla;
        _controller.limparErroDoCampo('uf');
      }
    });
  }

  Future<void> _escolherUf() async {
    final uf = await showModalBottomSheet<Uf>(
      context: context,
      showDragHandle: true,
      builder: (_) => SeletorUf(selecionada: Uf.daSigla(_uf.text)),
    );
    if (uf == null) return;
    _controller.limparErroDoCampo('uf');
    _uf.text = uf.sigla;
  }

  void _aoMudarWhatsapp(String texto) {
    _controller.limparErroDoCampo('whatsapp');
    if (texto.isNotEmpty == _comWhatsapp) return;
    setState(() => _comWhatsapp = texto.isNotEmpty);
  }

  void _restaurarMensagem() {
    _controller.limparErroDoCampo('whatsappMensagem');
    _mensagem.text = mensagemWhatsappPadrao;
  }

  Future<void> _salvar() async {
    if (!(_formulario.currentState?.validate() ?? false)) return;
    final controller = _controller;
    await controller.salvar(
      id: widget.filial?.id,
      nome: _nome.text,
      cep: _cep.text,
      logradouro: _logradouro.text,
      numero: _numero.text,
      complemento: _complemento.text,
      bairro: _bairro.text,
      cidade: _cidade.text,
      sePanfleto: _sePanfleto,
      whatsapp: _whatsapp.text,
      whatsappMensagem: _mensagem.text,
      uf: _uf.text,
    );
    if (!mounted) return;
    switch (controller.estado) {
      case FilialFormConcluido(:final filial):
        context.read<FiliaisController>().salva(filial);
        if (widget.obrigatoria) {
          await Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute<void>(
              settings: const RouteSettings(name: 'home'),
              builder: (_) => const HomeScreen(),
            ),
            (_) => false,
          );
          return;
        }
        mostrarAviso(context, 'Filial salva.');
        Navigator.of(context).pop();
      case FilialFormComFalha(:final falha):
        mostrarAviso(context, falha.mensagem, tipo: TipoAviso.erro);
      case FilialFormOcioso() || FilialFormEnviando():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<FilialFormController>();
    final enviando = controller.estado is FilialFormEnviando;
    return PopScope(
      canPop: !widget.obrigatoria,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: !widget.obrigatoria,
          title: Text(
            widget.obrigatoria
                ? 'Cadastre sua filial'
                : widget.filial == null
                ? 'Nova filial'
                : 'Editar filial',
          ),
        ),
        body: AppFormulario(
          chave: _formulario,
          children: [
            if (widget.obrigatoria) ...[
              Text(
                'Para começar, cadastre a primeira filial da sua loja.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: AppEspacamentos.md),
            ],
            AppCampoTexto(
              controller: _nome,
              rotulo: 'Nome da filial',
              icone: Icons.storefront_outlined,
              habilitado: !enviando,
              erro: controller.erroDoCampo('nome'),
              aoMudar: (_) => controller.limparErroDoCampo('nome'),
              validador: Validatorless.multiple([
                Validatorless.required('Informe o nome da filial.'),
                Validatorless.min(2, 'Mínimo de 2 caracteres.'),
              ]),
            ),
            const SizedBox(height: AppEspacamentos.md),
            AppCampoTexto(
              controller: _cep,
              rotulo: 'CEP',
              icone: Icons.markunread_mailbox_outlined,
              habilitado: !enviando,
              teclado: TextInputType.number,
              autofill: const [AutofillHints.postalCode],
              erro: controller.erroDoCampo('cep'),
              aoMudar: _aoMudarCep,
              sufixo: controller.buscandoCep
                  ? const Padding(
                      padding: EdgeInsets.all(AppEspacamentos.md),
                      child: SizedBox.square(
                        dimension: AppIcones.pequeno,
                        child: CircularProgressIndicator(
                          semanticsLabel: 'Buscando CEP',
                        ),
                      ),
                    )
                  : null,
              validador: Validatorless.multiple([
                Validatorless.required('Informe o CEP.'),
                (valor) => (valor ?? '').replaceAll('-', '').length == 8
                    ? null
                    : 'Digite um CEP com 8 números.',
              ]),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                CepInputFormatter(ponto: false),
              ],
            ),
            const SizedBox(height: AppEspacamentos.md),
            AppCampoTexto(
              controller: _logradouro,
              rotulo: 'Rua ou avenida',
              icone: Icons.signpost_outlined,
              habilitado: !enviando,
              autofill: const [AutofillHints.streetAddressLine1],
              erro: controller.erroDoCampo('logradouro'),
              aoMudar: (_) => controller.limparErroDoCampo('logradouro'),
              validador: Validatorless.required('Informe a rua ou avenida.'),
            ),
            const SizedBox(height: AppEspacamentos.md),
            AppCampoTexto(
              controller: _numero,
              rotulo: 'Número',
              icone: Icons.tag,
              habilitado: !enviando,
              erro: controller.erroDoCampo('numero'),
              aoMudar: (_) => controller.limparErroDoCampo('numero'),
              validador: Validatorless.required('Informe o número.'),
            ),
            const SizedBox(height: AppEspacamentos.md),
            AppCampoTexto(
              controller: _complemento,
              rotulo: 'Complemento (opcional)',
              icone: Icons.apartment_outlined,
              habilitado: !enviando,
              autofill: const [AutofillHints.streetAddressLine2],
              erro: controller.erroDoCampo('complemento'),
              aoMudar: (_) => controller.limparErroDoCampo('complemento'),
            ),
            const SizedBox(height: AppEspacamentos.md),
            AppCampoTexto(
              controller: _bairro,
              rotulo: 'Bairro',
              icone: Icons.map_outlined,
              habilitado: !enviando,
              erro: controller.erroDoCampo('bairro'),
              aoMudar: (_) => controller.limparErroDoCampo('bairro'),
              validador: Validatorless.required('Informe o bairro.'),
            ),
            const SizedBox(height: AppEspacamentos.md),
            AppCampoTexto(
              controller: _cidade,
              rotulo: 'Cidade',
              icone: Icons.location_city_outlined,
              habilitado: !enviando,
              autofill: const [AutofillHints.addressCity],
              erro: controller.erroDoCampo('cidade'),
              aoMudar: (_) => controller.limparErroDoCampo('cidade'),
              validador: Validatorless.required('Informe a cidade.'),
            ),
            const SizedBox(height: AppEspacamentos.md),
            AppCampoTexto(
              controller: _uf,
              rotulo: 'UF',
              icone: Icons.flag_outlined,
              habilitado: !enviando,
              somenteLeitura: true,
              aoTocar: _escolherUf,
              sufixo: const Icon(Icons.arrow_drop_down),
              erro: controller.erroDoCampo('uf'),
              validador: Validatorless.required('Escolha a UF.'),
            ),
            const SizedBox(height: AppEspacamentos.lg),
            Text(
              'WhatsApp da página',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppEspacamentos.xs),
            Text(
              'Esse número fica visível para quem abrir a página desta filial.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppEspacamentos.md),
            AppCampoTexto(
              controller: _whatsapp,
              rotulo: 'WhatsApp com DDD (opcional)',
              icone: Icons.phone_outlined,
              habilitado: !enviando,
              teclado: TextInputType.phone,
              erro: controller.erroDoCampo('whatsapp'),
              aoMudar: _aoMudarWhatsapp,
              validador: _validarWhatsapp,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                CelularInputFormatter(),
              ],
            ),
            if (_comWhatsapp) ...[
              const SizedBox(height: AppEspacamentos.md),
              AppCampoTexto(
                controller: _mensagem,
                rotulo: 'Mensagem inicial',
                icone: Icons.chat_outlined,
                habilitado: !enviando,
                teclado: TextInputType.multiline,
                acao: TextInputAction.newline,
                minimoLinhas: 3,
                maximoLinhas: 6,
                maximoCaracteres: whatsappMensagemMax,
                erro: controller.erroDoCampo('whatsappMensagem'),
                aoMudar: (_) =>
                    controller.limparErroDoCampo('whatsappMensagem'),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppBotaoTexto(
                  rotulo: 'Restaurar texto padrão',
                  aoPressionar: enviando ? null : _restaurarMensagem,
                ),
              ),
            ],
            const SizedBox(height: AppEspacamentos.md),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mostrar só o panfleto na página'),
              subtitle: const Text(
                'Vale só para esta filial. Sem panfleto vigente, a página mostra os produtos.',
              ),
              value: _sePanfleto,
              onChanged: enviando
                  ? null
                  : (valor) => setState(() => _sePanfleto = valor),
            ),
            const SizedBox(height: AppEspacamentos.lg),
            AppBotaoPrincipal(
              rotulo: 'Salvar filial',
              rotuloCarregando: 'Salvando',
              carregando: enviando,
              aoPressionar: _salvar,
            ),
          ],
        ),
      ),
    );
  }
}
