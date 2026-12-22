import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:tabloide_core/tabloide_core.dart';
import 'package:tabloide_web/src/features/acessos/acessos_controller.dart';
import 'package:tabloide_web/src/features/acessos/services/acessos_service_web.dart';
import 'package:tabloide_web/src/features/cadastro/cadastro_controller.dart';
import 'package:tabloide_web/src/features/cadastro/services/cadastro_service_web.dart';
import 'package:tabloide_web/src/features/categorias/categoria_form_controller.dart';
import 'package:tabloide_web/src/features/categorias/categorias_controller.dart';
import 'package:tabloide_web/src/features/categorias/services/categoria_service_web.dart';
import 'package:tabloide_web/src/features/filiais/filiais_controller.dart';
import 'package:tabloide_web/src/features/filiais/filial_form_controller.dart';
import 'package:tabloide_web/src/features/filiais/services/filial_service_web.dart';
import 'package:tabloide_web/src/features/home/paginas_publicadas_controller.dart';
import 'package:tabloide_web/src/features/home/services/home_service_web.dart';
import 'package:tabloide_web/src/features/home/plataforma/link_service_web.dart';
import 'package:tabloide_web/src/features/home/services/paginas_publicadas_service_web.dart';
import 'package:tabloide_web/src/features/links/link_item_controller.dart';
import 'package:tabloide_web/src/features/links/qr_codes_controller.dart';
import 'package:tabloide_web/src/features/links/plataforma/arquivo_service_web.dart';
import 'package:tabloide_web/src/features/links/services/link_item_service_web.dart';
import 'package:tabloide_web/src/features/login/login_controller.dart';
import 'package:tabloide_web/src/features/login/services/auth_service_web.dart';
import 'package:tabloide_web/src/features/pagina/pagina_controller.dart';
import 'package:tabloide_web/src/features/pagina/services/pagina_service_web.dart';
import 'package:tabloide_web/src/features/panfletos/panfleto_form_controller.dart';
import 'package:tabloide_web/src/features/panfletos/panfletos_controller.dart';
import 'package:tabloide_web/src/features/panfletos/services/panfleto_service_web.dart';
import 'package:tabloide_web/src/features/panfletos/plataforma/seletor_pdf.dart';
import 'package:tabloide_web/src/features/perfil/perfil_controller.dart';
import 'package:tabloide_web/src/features/perfil/services/perfil_service_web.dart';
import 'package:tabloide_web/src/features/produtos/produto_form_controller.dart';
import 'package:tabloide_web/src/features/produtos/produtos_controller.dart';
import 'package:tabloide_web/src/features/produtos/services/produto_service_web.dart';

List<SingleChildWidget> providersWeb() => [
  Provider<CadastroServiceWeb>(
    create: (context) => CadastroServiceWeb(
      context.read<CadastroRepository>(),
      context.read<Sessao>(),
    ),
  ),
  ChangeNotifierProvider<CadastroController>(
    create: (context) => CadastroController(
      context.read<CadastroServiceWeb>(),
      context.read<Analytics>(),
    ),
  ),
  Provider<AuthServiceWeb>(
    create: (context) =>
        AuthServiceWeb(context.read<AuthRepository>(), context.read<Sessao>()),
  ),
  ChangeNotifierProvider<LoginController>(
    create: (context) => LoginController(
      context.read<AuthServiceWeb>(),
      context.read<Analytics>(),
    ),
  ),
  Provider<FilialServiceWeb>(
    create: (context) => FilialServiceWeb(
      context.read<FilialRepository>(),
      context.read<CepRepository>(),
    ),
  ),
  ChangeNotifierProvider<FiliaisController>(
    create: (context) => FiliaisController(
      context.read<FilialServiceWeb>(),
      context.read<Analytics>(),
    ),
  ),
  ChangeNotifierProvider<FilialFormController>(
    create: (context) => FilialFormController(
      context.read<FilialServiceWeb>(),
      context.read<Analytics>(),
    ),
  ),
  Provider<PerfilServiceWeb>(
    create: (context) => PerfilServiceWeb(
      context.read<LojistaRepository>(),
      context.read<IdentidadeRepository>(),
    ),
  ),
  ChangeNotifierProvider<PerfilController>(
    create: (context) => PerfilController(context.read<PerfilServiceWeb>()),
  ),
  Provider<PanfletoServiceWeb>(
    create: (context) => PanfletoServiceWeb(context.read<PanfletoRepository>()),
  ),
  ChangeNotifierProvider<PanfletosController>(
    create: (context) =>
        PanfletosController(context.read<PanfletoServiceWeb>()),
  ),
  ChangeNotifierProvider<PanfletoFormController>(
    create: (context) => PanfletoFormController(
      context.read<PanfletoServiceWeb>(),
      context.read<Analytics>(),
    ),
  ),
  Provider<LinkItemServiceWeb>(
    create: (context) => LinkItemServiceWeb(
      context.read<LinkItemRepository>(),
      context.read<FuncionalidadesRepository>(),
      context.read<LojistaRepository>(),
    ),
  ),
  ChangeNotifierProvider<LinkItemController>(
    create: (context) => LinkItemController(context.read<LinkItemServiceWeb>()),
  ),
  ChangeNotifierProvider<QrCodesController>(
    create: (context) => QrCodesController(context.read<LinkItemServiceWeb>()),
  ),
  Provider<ArquivoServiceWeb>(create: (_) => ArquivoServiceWeb()),
  Provider<CategoriaServiceWeb>(
    create: (context) =>
        CategoriaServiceWeb(context.read<CategoriaRepository>()),
  ),
  ChangeNotifierProvider<CategoriasController>(
    create: (context) =>
        CategoriasController(context.read<CategoriaServiceWeb>()),
  ),
  ChangeNotifierProvider<CategoriaFormController>(
    create: (context) => CategoriaFormController(
      context.read<CategoriaServiceWeb>(),
      context.read<LinkItemServiceWeb>(),
      context.read<Analytics>(),
    ),
  ),
  Provider<ProdutoServiceWeb>(
    create: (context) => ProdutoServiceWeb(context.read<ProdutoRepository>()),
  ),
  ChangeNotifierProvider<ProdutosController>(
    create: (context) => ProdutosController(context.read<ProdutoServiceWeb>()),
  ),
  ChangeNotifierProvider<ProdutoFormController>(
    create: (context) => ProdutoFormController(
      context.read<ProdutoServiceWeb>(),
      context.read<LinkItemServiceWeb>(),
      context.read<Analytics>(),
    ),
  ),
  Provider<PaginaServiceWeb>(
    create: (context) => PaginaServiceWeb(
      context.read<EstruturaRepository>(),
      context.read<IdentidadeRepository>(),
      context.read<PanfletoRepository>(),
      context.read<ConfiguracaoPaginaRepository>(),
    ),
  ),
  ChangeNotifierProvider<PaginaController>(
    create: (context) => PaginaController(
      context.read<PaginaServiceWeb>(),
      context.read<Analytics>(),
    ),
  ),
  Provider<PaginasPublicadasServiceWeb>(
    create: (context) => PaginasPublicadasServiceWeb(
      context.read<IdentidadeRepository>(),
      context.read<LojistaRepository>(),
      context.read<FilialRepository>(),
    ),
  ),
  ChangeNotifierProvider<PaginasPublicadasController>(
    create: (context) => PaginasPublicadasController(
      context.read<PaginasPublicadasServiceWeb>(),
    ),
  ),
  Provider<LinkServiceWeb>(
    create: (context) => LinkServiceWeb(analytics: context.read<Analytics>()),
  ),
  Provider<SeletorPdf>(create: (_) => const SeletorPdf()),
  Provider<ImagePicker>(create: (_) => ImagePicker()),
  Provider<HomeService>(
    create: (context) => HomeServiceWeb(
      context.read<HomeRepository>(),
      context.read<FuncionalidadesRepository>(),
    ),
  ),
  Provider<AcessosServiceWeb>(
    create: (context) => AcessosServiceWeb(context.read<AcessosRepository>()),
  ),
  ChangeNotifierProvider<AcessosController>(
    create: (context) => AcessosController(
      context.read<AcessosServiceWeb>(),
      context.read<Analytics>(),
    ),
  ),
];
