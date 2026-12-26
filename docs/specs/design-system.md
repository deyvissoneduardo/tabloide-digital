# Design System — Tabloide Digital (painel do lojista)

> Gerado por `agent-spec-design-system-bootstrap` em 23/10/2026 (modo BOOTSTRAP); atualizado em 23/10/2026 com a tela de login e a regra de telas por plataforma. Atualize via a mesma skill (enriquecimento) ou via promoções da `agent-spec-generate-design`.
> Fonte canônica da identidade visual do painel. **Todo pacote, tela, page, screen e widget de `packages/app`, `packages/web` e `lib/` segue este documento**; as regras verificáveis estão em `packages/core/test/arquitetura/design_system_test.dart` e quebram o `melos run test`.

## 1. Identificação

- **Produto**: Tabloide Digital — painel do lojista, com identidade única (nome, logo e cores do Tabloide Digital).
- **Frente(s)**: ambas — app (Android/iOS) e web, com o mesmo painel. **Mobile first**: o layout base é o do celular; telas largas só acrescentam.
- **Stack de UI**: Flutter (Dart `^3.13.0`), Material 3 (`useMaterial3: true`).
- **Biblioteca de UI base**: widgets Material puros, estilizados só pelo `ThemeData` (`AppTheme.claro`). Não há kit de componentes próprio; o core só oferece os padrões de feedback que o Material não tem (seção 5).
- **Fontes desta consolidação**: codebase (`packages/core/lib/src/theme/`, `packages/core/lib/src/widgets/`, telas `home` e `login`); docs `Tabloide Digital — Regras de Front-end (MVP).md` e `Regras de Negócio e Requisitos Não Funcionais (MVP).md`; questionário com o usuário em 23/10/2026. Sem Figma.

---

## 2. Fundações (tokens)

Todos os tokens moram em `packages/core/lib/src/theme/` e saem pelo barrel `package:tabloide_core/tabloide_core.dart`.

### 2.1 Cores

A cor é a do **Tabloide Digital**: o esquema é derivado de `AppCores.primaria` (`#1565C0`) e `AppCores.secundaria` (`#FFB300`) com `ColorScheme.fromSeed(dynamicSchemeVariant: fidelity)`. A cor exata é usada sempre que tiver contraste ≥ 4.5 com branco ou preto; senão fica o tom calculado.

| Token | Valor | Uso | Origem |
|---|---|---|---|
| `colorScheme.primary` / `onPrimary` | `AppCores.primaria` (`#1565C0`) | botão principal, ícones de destaque, foco de campo | [derivado] `app_theme.dart` |
| `colorScheme.secondary` / `secondaryContainer` | `AppCores.secundaria` (`#FFB300`) | indicador da navegação, destaques secundários | [derivado] `app_theme.dart` |
| `colorScheme.surface` / `onSurface` | do esquema | fundo de tela, card, AppBar, dialog | [derivado] `app_theme.dart` |
| `colorScheme.onSurfaceVariant` | do esquema | texto de apoio (mensagens, legendas, "Em breve") | [derivado] |
| `colorScheme.outlineVariant` | do esquema | borda de card, divisórias, borda inferior da AppBar | [usuário] forma "suave e plana" |
| `colorScheme.outline` | do esquema | borda de campo de texto | [usuário] |
| `colorScheme.surfaceContainerHighest` | do esquema | bloco de skeleton | [usuário] loading |
| `AppCores.erro` (= `colorScheme.error`) | `#B3261E` | erro de validação, falha, ação destrutiva | [derivado] `app_cores.dart` |
| `AppCores.sucesso` | `#2E7D32` | confirmação | [derivado] |
| `AppCores.alerta` | `#ED6C02` | aviso (ex.: lojista desativado, só consulta) | [derivado] |
| `AppCores.info` | `#0277BD` | aviso informativo (separado da primária, para o aviso não se confundir com ação) | [derivado] |
| `AppCores.neutroClaro` | `#F5F5F5` | fundo neutro | [derivado] |
| `AppCores.whatsapp` / `AppCores.sobreWhatsapp` | `#25D366` / `#FFFFFF` | botão de WhatsApp da prévia (RN63): verde fixo da marca WhatsApp, igual ao `--cor-whatsapp` da página pública; não segue as cores do lojista | [marca WhatsApp] |

**Regra**: tela nunca declara cor. Use `Theme.of(context).colorScheme.*` ou `AppCores.*`. Proibido `Color(0x…)`, `Color.fromARGB/RGBO` e `Colors.*` (exceto `Colors.transparent`).

**Cores da página do lojista (prévia)**: `AppCoresPagina` (`app_cores_pagina.dart`) resolve as **10 cores** da aparência da página (`ConfiguracaoPaginaResponse.cores`, `plano_pagina_publica_melhorias/plano.md` §4.4), iguais na API e na página pública React: cor escolhida (`#RRGGBB` maiúsculo) usada **exatamente**, sem ajuste de contraste (U13 — o antigo `corDeTexto` saiu); ausente/inválida = padrão. Padrões: `primaria` #1565C0, `secundaria` #996B00, `texto` #1F1F1F, `textoSuave` #5C5C5C, `fundoCartao` #FFFFFF, `fundoPagina` #F3F4F6, `neutra` #EEEEEE, `sobreCor` #FFFFFF; `fundoBanner` e `categoria` = primária resolvida (tabela testada em `app_cores_pagina_test.dart`). Uso: primária → fundo do cabeçalho, iniciais, nome e preço do produto, botões; secundária → barra da categoria, selo "-N%", descrição/observação, "Válido até" do panfleto; texto → "Nenhuma oferta", chip "válido até dd/mm"; textoSuave → "N ofertas", quantidade, "de R$ X", ícone sem foto; fundoCartao → cartões e área/pílula do panfleto; fundoPagina → fundo; neutra → "sem foto" e chip de validade; sobreCor → texto/ícones do cabeçalho e do banner, caixa do logo, texto do selo e dos botões; fundoBanner → fundo do banner; categoria → nome da categoria. Só a prévia usa essas cores; o painel continua no tema. Fixos: `brilhoCabecalho` (branco 12% → 0%, cabeçalho e banner) e as sombras `sombraCartao`, `sombraPanfleto` e `sombraLogo` — **única exceção** à regra "nada tem sombra" (§2.4), restrita à prévia.

**Identidade**: `AppMarca.nome` (`'Tabloide Digital'`) e `AppMarca.logo` (`packages/core/assets/logo.png`, com 2.0x/3.0x) em `app_marca.dart`. Na tela, use `MarcaLogo`/`MarcaNome`. Ícones (app/web), favicon e splash saem da arte em `assets/marca/` (raiz) via `flutter_launcher_icons`/`flutter_native_splash`; ver `assets/marca/README.md`. A arte atual é provisória.

### 2.2 Tipografia

Fonte do sistema: Roboto (Android/web) e SF (iOS), sem dependência nem download. Isso ajuda no RNF02 (3 s no 4G fraco). Escala do Material 3 com os ajustes de peso de `AppTipografia`.

| Estilo | Peso | Uso | Origem |
|---|---|---|---|
| `headlineSmall` | 400 | números de resumo (ex.: total de produtos no ar) | [derivado] |
| `titleLarge` | **700** | nome do produto, título de tela/dialog | [derivado] `app_tipografia.dart` |
| `titleMedium` | **600** | título de card, de estado vazio, de seção | [derivado] |
| `bodyLarge` | 400 | mensagem de falha, texto principal | [usuário] |
| `bodyMedium` | 400 | texto corrido, mensagens de apoio | [derivado] |
| `labelLarge` | **600** | rótulo de botão | [derivado] |

**Regra**: estilo de texto sai sempre de `Theme.of(context).textTheme.*`, ajustado só com `copyWith(color: colorScheme.*)`. Proibidos `TextStyle(`, `fontSize:` e `fontFamily:` em tela.

### 2.3 Espaçamento

- **Escala**: 4 pt.

| Token | Valor | Uso típico | Origem |
|---|---|---|---|
| `AppEspacamentos.xs` | 4 | entre ícone e texto colados | [derivado] `app_espacamentos.dart` |
| `AppEspacamentos.sm` | 8 | entre itens de lista, entre logo e nome | [derivado] |
| `AppEspacamentos.md` | 16 | margem de tela no celular, padding de card e campo | [derivado] |
| `AppEspacamentos.lg` | 24 | entre blocos, padding de estados vazio/falha | [derivado] |
| `AppEspacamentos.xl` | 32 | separação de seções em telas largas | [derivado] |

**Regra**: proibido número solto em `EdgeInsets.*` e `SizedBox(width/height:)`.

### 2.4 Raios e sombras

Forma "suave e plana": nada tem sombra, a separação vem de borda fina.

| Token | Valor | Uso | Origem |
|---|---|---|---|
| `AppRaios.sm` / `bordaSm` | 8 | chip, SnackBar | [usuário] |
| `AppRaios.md` / `bordaMd` | 12 | card, campo de texto, skeleton | [usuário] |
| `AppRaios.lg` / `bordaLg` | 16 | dialog, bottom sheet (topo), FAB | [usuário] |
| `AppRaios.xl` | 24 | base do cabeçalho da prévia da página (igual à página pública) | [usuário] |
| `AppRaios.pilula` / `bordaPilula` | 999 | todos os botões | [usuário] |
| Elevação | 0 | card, FAB, NavigationBar, AppBar ao rolar | [usuário] |

**Regra**: proibidos `BorderRadius.circular(<número>)`, `Radius.circular(<número>)` e `elevation: <número>` em tela; o tema já define.

### 2.5 Iconografia

- **Biblioteca**: Material Symbols via `Icons.*` (já incluído no Flutter). Contorno (`*_outlined`) para estado normal e preenchido para selecionado (ver `SecaoPainel.icone`/`iconeSelecionado`).
- **Tamanhos canônicos** (`AppIcones`): `pequeno` 20 (dentro de botão/campo), `padrao` 24 (navegação, listas), `destaque` 48 (estado vazio/falha, logo no menu lateral).
- **Regra**: proibido `size: <número>`.

---

## 3. Layout

Classes de tamanho do Material 3, em `AppLayout` + `ClasseTamanho` (`app_layout.dart`). Mobile first: projete primeiro o compacto.

### 3.1 Breakpoints (web e app)

| Classe | Largura | Navegação | Conteúdo |
|---|---|---|---|
| `ClasseTamanho.compacto` | < 600 | `AppBar` com `MarcaLogo` + `MarcaNome` e `NavigationBar` embaixo | coluna única, margem `md` |
| `ClasseTamanho.medio` | 600 – 839 | `NavigationRail` recolhido (só logo, rótulos sob os ícones) | coluna única |
| `ClasseTamanho.expandido` | ≥ 840 | `NavigationRail` estendido (`AppLayout.larguraMenuLateral` = 220) com logo e nome | centralizado, máx. `AppLayout.larguraMaximaConteudo` (1200) |

- Tokens da seção Página e da home (`AppLayout`): `larguraPrevia` 420 (prévia simula um celular), `ladoLogoPrevia` 64 (bloco do logo no cabeçalho da prévia), `larguraBotaoLojaAppPrevia` 210 (largura máxima do botão de loja de aplicativos quando só há um), `larguraCartaoProdutoPrevia` 156, `colunasGradePrevia` 2 (grade única sem nome da categoria), `proporcaoFotoBanner` 16/9 (foto da campanha do banner), `larguraCartaoProdutoEditor` 140, `alturaCarrosselEditor` 168 (faixa horizontal do editor) `ladoQrCode` 160 (QR Code no card da filial), `alturaGrafico` 200 (gráfico de linha dos acessos por dia) e `alturaGraficoBarras` 140 (barras de pico e número do dia único).
- Formulários (filial, panfleto, produto, cadastro, login) ficam limitados a `AppLayout.larguraMaximaFormulario` (600) em qualquer classe.
- Obter a classe: `ClasseTamanho.de(context)`. Proibido comparar largura com número solto (`largura < 600`) e usar `MediaQuery.of(context).size`.
- Referências implementadas: `packages/web/lib/src/features/home/home_screen.dart` (navegação por classe) e `packages/web/lib/src/features/login/login_screen.dart` (formulário centralizado, igual ao do app em qualquer classe, limitado a `larguraMaximaFormulario`).

### 3.2 Classes de tamanho e adaptação (mobile)

- **Orientações**: retrato é o caso principal; paisagem segue as mesmas classes.
- **Tablet**: no app, hoje só a home usa a navegação compacta. **Débito**: levar o `NavigationRail` das classes médio/expandido para o app.
- **iOS / Android**: mesmo tema Material nos dois; a fonte muda pelo sistema.

### 3.3 Densidade

- Confortável (`VisualDensity` padrão), alvo de toque mínimo `AppLayout.alvoMinimo` (48) e `MaterialTapTargetSize.padded`. Público é lojista não técnico usando o celular (RNF09).

---

## 4. Tema

- **Modos suportados**: **só claro**. `MaterialApp` usa `title: AppMarca.nome`, `theme: AppTheme.claro()` e `themeMode: ThemeMode.light`. O tema escuro foi removido do código; proibidos `darkTheme:`, `ThemeMode.dark/system` e `AppTheme.escuro`.
- **Estratégia de theming**: um `ThemeData` central (`AppTheme.claro`) gerado das cores do Tabloide, com tema configurado para cada componente Material. Tela usa o widget Material puro (`FilledButton`, `TextField`, `Card`…) sem `style:` próprio.
- **Tokens semânticos**: os papéis do `ColorScheme` (`primary`, `surface`, `outlineVariant`, `error`…) mais `AppCores` para status.

---

## 5. Biblioteca de Componentes

Os widgets Material são os componentes; o visual vem do tema:

| Componente Material | Como o tema deixa | Uso canônico |
|---|---|---|
| `FilledButton` | pílula, altura mín. 48, `labelLarge` | ação principal da tela (1 por tela): "Salvar", "Cadastrar filial" |
| `OutlinedButton` | idem, com contorno | ação secundária |
| `TextButton` | idem, sem fundo | ação terciária, "Cancelar" em dialog |
| `TextField` / `TextFormField` | contorno, raio 12, preenchido com `surface`, foco 2 px na primária, erro na cor de erro | todo campo de formulário |
| `Card` | plano, borda `outlineVariant`, raio 12, margem inferior `sm` | item de lista (filial, panfleto, produto) |
| `ListTile` | padding horizontal `md` | conteúdo de card e listas |
| `Chip` | raio 8 | categoria, status de vigência |
| `AlertDialog` | raio 16, sem tint | confirmação (via `confirmarExclusao`) |
| `SnackBar` | flutuante, raio 8 | retorno de ação (via `mostrarAviso`) |
| `NavigationBar` / `NavigationRail` | sem elevação, indicador `secondaryContainer` | navegação principal |
| `AppBar` | `surface`, borda inferior, sem sombra ao rolar | topo da tela no compacto |

Componentes próprios do core (contrato de reuso: importe pelo barrel `package:tabloide_core/tabloide_core.dart`, nunca recrie):

| Componente | Referência | Variantes | Uso canônico |
|---|---|---|---|
| `AppBotaoPrincipal` | `packages/core/lib/src/widgets/app_botao_principal.dart` | `carregando`, `rotuloCarregando` | ação principal da tela ("Entrar", "Cadastrar"): `ElevatedButton` em `primary`, raio `bordaMd`, texto `titleMedium` em `onPrimary`; carregando = desabilitado com spinner em `secondary` |
| `AppBotaoTexto` | `packages/core/lib/src/widgets/app_botao_texto.dart` | — | ação de navegação secundária ("Cadastre-se"), texto `titleMedium` em `primary` |
| `AppCampoTexto` | `packages/core/lib/src/widgets/app_campo_texto.dart` | `validador`, `erro` (da API), `teclado`, `acao`, `autofill`, `autocorrecao`, `habilitado`, `inputFormatters` (máscara `brasil_fields`, vinda de `app`/`web`), `somenteLeitura` + `aoTocar` (campo que abre seletor), `sufixo` (ex.: spinner de busca), `minimoLinhas`/`maximoLinhas` (texto longo, ex.: mensagem do WhatsApp com `teclado: multiline` + `acao: newline`), `maximoCaracteres` (corta no limite e mostra o contador "x/max"), `ajuda` (texto abaixo do campo; o erro toma o lugar dela) | todo campo de texto com rótulo e ícone |
| `AppCampoSenha` | `packages/core/lib/src/widgets/app_campo_senha.dart` | mesmos do campo de texto | senha, com mostrar/ocultar (estado de visibilidade no próprio widget) |
| `AppAceiteTermos` | `packages/core/lib/src/widgets/app_aceite_termos.dart` | `aoMudar`, `aoAbrirTermos`, `aoAbrirPrivacidade`, `validador`, `erro` (da API), `habilitado`, `valorInicial` | caixa de aceite "Li e aceito os Termos de Uso e a Política de Privacidade" (LGPD), com os dois nomes como links e erro abaixo; participa do `Form`. Links em `LinksLegais` (`--dart-define=PAGINA_PUBLICA_URL`): tela de cadastro |
| `AppCampoSelecao<T>` | `packages/core/lib/src/widgets/app_campo_selecao.dart` | `valor`, `opcoes`, `rotuloDe`, `validador`, `erro` (da API), `habilitado` | campo de escolha com rótulo e ícone (`DropdownButtonFormField`): UF da filial na web |
| `AppCartaoFilial` | `packages/core/lib/src/widgets/app_cartao_filial.dart` | `emUso` (chip "Em uso"), `aoTocar`, `aoEscolherAcao` (menu Usar/Editar/Excluir), `podeExcluir`; filial com WhatsApp mostra `Icons.chat_outlined` pequeno em `onSurfaceVariant` com tooltip "WhatsApp na página" | item de filial na seção Filiais e na escolha de filial; com `podeExcluir: false` o "Excluir" fica desabilitado com o motivo |
| `AppCartaoPanfleto` | `packages/core/lib/src/widgets/app_cartao_panfleto.dart` | `aoTocar`, `aoEscolherAcao` (menu Editar/Excluir; "Editar" só se `editavel`, RN26) | item de panfleto: miniatura (`Image.network(urlArquivo)`, `cover`, texto alternativo "Panfleto <situação> de dd/mm/aaaa"; panfleto **PDF** → ícone `picture_as_pdf_outlined` na primária, texto alternativo "Panfleto em PDF <situação> de dd/mm/aaaa"), título "Vigente desde dd/mm/aaaa" / "Agendado para dd/mm/aaaa", subtítulo "Válido até dd/mm" ou "Sem data limite"; golden `panfleto_componentes` |
| `AppCampoImagem` | `packages/core/lib/src/widgets/app_campo_imagem.dart` | `bytes` (escolhida, ainda não enviada) ou `url`, `aoEscolher`, `aoRemover` (opcional), `carregando`, `erro`, `ajuda`, `proporcao`, `nomePdf` (estado "PDF": ícone de PDF, nome do arquivo e "PDF de 1 página" no lugar da prévia; vence `bytes`/`url`), `aoEscolherPdf` (mostra "Escolher PDF"), `aoTirarFoto` (mostra "Tirar foto", ícone `photo_camera_outlined`; desabilitado com `carregando`) | imagem de panfleto e foto de produto (a foto de produto também oferece "Tirar foto", câmera via `ImageSource.camera`): prévia `contain` limitada a `AppLayout.alturaPreviaImagem` (320), botão "Escolher imagem"/"Trocar imagem" com spinner quando `carregando`, "Remover imagem" (`TextButton`) só com imagem e `aoRemover`, erro abaixo no `colorScheme.error` (RNF05). Quem escolhe a imagem é a tela (`image_picker`) |
| `AppCartaoCategoria` | `packages/core/lib/src/widgets/app_cartao_categoria.dart` | `aoTocar`, `aoEscolherAcao` (menu Renomear/Link e QR Code/Excluir; o link só com `categoria.link`), `linkLiberado` ("Editar" no lugar de "Renomear") | item de categoria: ícone `category_outlined` na primária, nome e contagens "12 vigentes · 3 agendados · 7 vencidos" (só as não zeradas; sem produtos → "Nenhum produto"). Sem `podeExcluir` (RN20), "Excluir" fica desabilitado com o motivo; golden `produto_componentes` |
| `AppCartaoProduto` | `packages/core/lib/src/widgets/app_cartao_produto.dart` | `aoTocar`, `aoEscolherAcao` (menu Editar/Link e QR Code/Excluir; o link só com `produto.link`; "Editar" só se `editavel`, RN26) | item de produto: foto 48 (`cover`, texto alternativo "Foto de <nome>", sem foto → `sell_outlined`), título "<nome> · <quantidade>", preço `R$ 9,90` ou "de R$ X por R$ Y" (RN32, `Centavos.formatar`) e `AppSeloVigencia` com a data: vigente "válido até dd/mm"/"sem data limite", agendado "começa em dd/mm/aaaa · válido até dd/mm", vencido "venceu em dd/mm/aaaa"; golden `produto_componentes` |
| `AppSeloVigencia` | `packages/core/lib/src/widgets/app_selo_vigencia.dart` | `situacao` (`SituacaoVigencia`) | `Chip` compacto com borda e texto (`labelSmall`) na cor da situação: "Em vigência" `AppCores.sucesso`, "Agendado" `AppCores.info`, "Vencido" `AppCores.erro`; golden `produto_componentes` |
| `AppCampoData` | `packages/core/lib/src/widgets/app_campo_data.dart` | `valor`, `primeiraData`/`ultimaData` (limites do calendário, RN42), `aoMudar`, `aoLimpar` (opcional), `validador`, `erro`, `dica`, `habilitado` | data só de dia (RN24): campo só leitura em `dd/mm/aaaa` que abre o `showDatePicker` só calendário; vigência de panfleto e produto |
| `AppSeletorCor` | `packages/core/lib/src/widgets/app_seletor_cor.dart` | `validador`, `erro` (da API), `habilitado`, `aoMudar`, `ajuda` (texto de apoio, ex.: a cor padrão) | cor em `#RRGGBB`: campo com máscara hex (maiúsculas, 6 dígitos), amostra da cor à esquerda e botão de paleta que abre o `ColorPicker` (`flutter_colorpicker`) em diálogo "Cancelar"/"Usar cor"; golden `identidade_componentes` |
| `AppLogoIdentidade` | `packages/core/lib/src/widgets/app_logo_identidade.dart` | `url` (nula = sem logo), `nome`, `tamanho` | logo do lojista (`Image.network`, `contain`) em quadro `surfaceContainerHighest` com raio `bordaMd`; sem logo → ícone de adicionar imagem; falha → ícone de imagem quebrada |
| `AppFormulario` | `packages/core/lib/src/widgets/app_formulario.dart` | `chave` (`GlobalKey<FormState>`) | corpo de tela de formulário: `SafeArea`, rolagem, padding `md`, largura máx. `larguraMaximaFormulario`, coluna esticada |
| `AppMarcaDestaque` | `packages/core/lib/src/widgets/app_marca_destaque.dart` | — | logo grande (`AppIcones.destaque`) e nome do produto centralizados (login) |
| `AppMarcaCabecalho` | `packages/core/lib/src/widgets/app_marca_cabecalho.dart` | — | logo pequena + nome em linha (título da `AppBar`, menu lateral) |
| `AppConteudoSecao` | `packages/core/lib/src/widgets/app_conteudo_secao.dart` | `secao` | seção do painel ainda não implementada ("Em breve") |
| `MarcaLogo` | `packages/core/lib/src/widgets/marca_logo.dart` | `altura` | logo do Tabloide (`AppMarca.logo`, asset em `packages/core/assets/`; iniciais se a imagem falhar) |
| `MarcaNome` | `packages/core/lib/src/widgets/marca_nome.dart` | `estilo` | nome do produto (`AppMarca.nome`), 1 linha com reticências |
| `Esqueleto` / `EsqueletoLista` | `packages/core/lib/src/widgets/esqueleto.dart` | `altura`, `largura` / `quantidade`, `altura` | carregamento de lista e card |
| `EstadoVazio` | `packages/core/lib/src/widgets/estado_vazio.dart` | com ou sem ação | lista/seção sem itens |
| `EstadoFalha` | `packages/core/lib/src/widgets/estado_vazio.dart` | `icone` | falha ao carregar, com "Tentar de novo" |
| `confirmarExclusao(...)` | `packages/core/lib/src/widgets/feedback.dart` | — | toda exclusão (RN12, RN20) |
| `confirmar(...)` | `packages/core/lib/src/widgets/feedback.dart` | `rotuloCancelar` (padrão "Cancelar") | confirmação de ação não destrutiva (ex.: "Sair do painel?", "Descartar as mudanças?" com "Continuar editando"), botão de confirmar no tema |
| `AppPreviaPagina` | `packages/core/lib/src/widgets/app_previa_pagina.dart` | `dados` (`DadosPagina`), `categorias` (ordem em edição), `configuracao` (aparência em edição; `null` = `dados.configuracao`), `bytesLogoBanner`/`bytesFotoBanner` (imagens escolhidas e ainda não publicadas, T6), `aoAbrirPdf`, `aoAbrirLojaApp` (recebe o link da loja tocada, RN69), `comBotaoWhatsapp` (reserva espaço no fim para o botão flutuante, RN63) | prévia nativa da página pública — **referência visual do React**: moldura de até `larguraPrevia` com fundo `fundoPagina`; topo = `AppPreviaBanner` se o banner está ligado e não há panfleto em exibição (U8), senão `AppPreviaCabecalho`; logo abaixo do topo, `AppPreviaLojasApp`; conteúdo = só o panfleto (`AppPreviaPanfleto`), ou "Nenhuma oferta no momento." (cartão `fundoCartao`, texto `texto`), ou as categorias **com produtos** (RN41) em `AppPreviaCategoria` — ou `AppPreviaGradeProdutos` com `exibirNomeCategoria` desligado; com `comBotaoWhatsapp`, espaço extra embaixo para o botão não cobrir o último item; golden `pagina_previa` |
| `AppPreviaRolavel` | `packages/core/lib/src/widgets/app_previa_rolavel.dart` | `previa` (a `AppPreviaPagina`), `aoAbrirWhatsapp` | área rolável da prévia (padding `md`); com `aoAbrirWhatsapp`, `AppPreviaBotaoWhatsapp` **fixo** no canto inferior direito da moldura (`md`), por cima do conteúdo e visível durante a rolagem, como o botão flutuante da página pública; aparece também com panfleto; app e web usam na `PreviaPagina` |
| `AppPreviaBotaoWhatsapp` | `packages/core/lib/src/widgets/app_previa_botao_whatsapp.dart` | `aoTocar` | botão redondo de 56 px (`xl + lg`) em `AppCores.whatsapp` com `Icons.chat` em `sobreWhatsapp` (o Material não tem o ícone oficial) e tooltip "Conversar no WhatsApp"; usado pelo `AppPreviaRolavel`; app e web abrem o `linkWhatsapp(numero, mensagem)` (`wa.me`) pelo `LinkService` — pelo painel o clique não é contado |
| `AppPreviaLojasApp` | `packages/core/lib/src/widgets/app_previa_lojas_app.dart` | `lojas` (`LojasAppResponse`), `cores`, `aoAbrir` (recebe o link) | botões "Baixar no Google Play" e "Baixar na App Store" (RN69) na `primaria` com ícone e texto em `sobreCor`, raio `md` e altura mínima `alvoMinimo`; só a loja liberada **e** com link; as duas dividem a linha, uma só fica centralizada com até `larguraBotaoLojaAppPrevia`; nenhuma → não ocupa espaço; aparece também com panfleto; golden `pagina_previa` |
| `AppPreviaCabecalho` | `packages/core/lib/src/widgets/app_previa_cabecalho.dart` | `identidade`, `cores` | faixa na `primaria` com raio `AppRaios.xl` embaixo e `brilhoCabecalho`; logo (ou `iniciais`, até 2 letras como na página pública) num bloco `sobreCor` de `ladoLogoPrevia` + `nomeFantasia` em `titleLarge` `sobreCor`; nunca mostra a filial (U9) |
| `AppPreviaBanner` | `packages/core/lib/src/widgets/app_previa_banner.dart` | `banner` (`BannerResponse`), `cores`, `bytesLogo`, `bytesFoto` | substitui o cabeçalho (RN46): mesmo container (raio `xl` embaixo, brilho, padding 16/20/16/28) com fundo `fundoBanner`; linha [logo 64×64 no bloco `sobreCor`, só se houver] [nome `titleLarge` w800 `sobreCor`, até 2 linhas, só se houver] e, `md` abaixo, foto `AspectRatio(16/9)` `cover` com raio `lg` **ou** descrição `bodyMedium` `sobreCor`. Sem nada → só a faixa. Bytes locais vencem a URL; erro de imagem → `broken_image` |
| `AppPreviaGradeProdutos` | `packages/core/lib/src/widgets/app_previa_grade_produtos.dart` | `categorias`, `cores` | grade única (U10): todos os produtos na ordem categoria 1, categoria 2…, `colunasGradePrevia` colunas, padding 16/20/16/16, espaço de 12 entre colunas e linhas, cartões da mesma linha com a mesma altura; sem título, contador nem barra |
| `AppPreviaCategoria` | `packages/core/lib/src/widgets/app_previa_categoria.dart` | `categoria`, `cores` (`AppCoresPagina`) | nome da categoria em `titleLarge` na cor `categoria` com barra na `secundaria`, total ("1 oferta"/"N ofertas") em `textoSuave` e produtos na horizontal com a mesma altura |
| `AppPreviaProduto` | `packages/core/lib/src/widgets/app_previa_produto.dart` | `produto`, `cores`, `largura` (padrão `larguraCartaoProdutoPrevia`; `null` ocupa a coluna da grade) | cartão `fundoCartao` com `sombraCartao`: foto quadrada (`cover`, "Foto de <nome>", sem foto → `sell` em `textoSuave` sobre `neutra`), selo "-N%" `secundaria` + `sobreCor` quando há "de/por" (`percentualDesconto`), nome e preço na `primaria`; quantidade e "de R$ X" riscado (RN32) em `textoSuave`; descrição na `secundaria`; observação em etiqueta com borda na `secundaria` e "válido até dd/mm" (RN31) em etiqueta `neutra` com texto `texto`. Agendado sem selo de agendamento (D10) |
| `AppPreviaPanfleto` | `packages/core/lib/src/widgets/app_previa_panfleto.dart` | `panfleto`, `cores`, `aoAbrirPdf` | cartão `fundoCartao` com `sombraPanfleto`: imagem → `Image.network(urlArquivo)` `contain` na proporção `largura/altura`; PDF → ícone na `primaria`, nome do arquivo em `texto` e "Panfleto em PDF de 1 página" em `textoSuave` (D13, o Flutter não desenha o PDF) + `FilledButton` "Abrir PDF" `primaria`/`sobreCor`; "Válido até dd/mm" (`secundaria`) em pílula `fundoCartao` quando há data limite |
| `AppCampoCampanha` | `packages/core/lib/src/widgets/app_campo_campanha.dart` | `tipo` (`TipoCampanha`), `descricao` (controller), `aoMudarTipo`, `bytesFoto`, `urlFoto`, `aoEscolherFoto`, `aoRemoverFoto`, `erroFoto`, `aoMudarDescricao`, `validadorDescricao`, `habilitado` | campanha do banner (U5): `SegmentedButton` **Foto / Descrição / Nenhuma**; Foto → `AppCampoImagem` 16:9 com ajuda "Exibida em 16:9. JPEG, PNG ou WebP de até 10 MB."; Descrição → texto multilinha com contador de `maxDescricaoCampanha` (280); Nenhuma → texto de apoio; golden `pagina_campanha` |
| `AppEditorCategoria` | `packages/core/lib/src/widgets/app_editor_categoria.dart` | `categoria`, `indice`, `habilitado`, `aoMoverProduto(de, para)` (índices do `onReorderItem`), `aoSubir`, `aoDescer`, `aoProdutoEsquerda`, `aoProdutoDireita`, `aoTocarProduto`, `produtoCarregando` | `Card` com alça (`ReorderableDragStartListener`, `drag_indicator`), nome e "N produtos"; abaixo, `ReorderableListView` horizontal de `AppEditorProduto` com altura `alturaCarrosselEditor`; sem produtos → "Sem produtos vigentes ou agendados". Ações semânticas "Mover para cima/baixo" (RNF10). `habilitado: false` esconde alças e ações; golden `pagina_editor` |
| `AppEditorProduto` | `packages/core/lib/src/widgets/app_editor_produto.dart` | `produto`, `indice`, `habilitado`, `aoEsquerda`, `aoDireita`, `aoTocar`, `carregando` | cartão de largura `larguraCartaoProdutoEditor` com alça, foto pequena, nome e preço; toque (`InkWell`) abre o formulário do produto (U17), desligado com `habilitado: false`; `carregando` troca a alça por spinner; ações semânticas "Mover para a esquerda/direita" |
| `AppCartaoPaginaFilial` | `packages/core/lib/src/widgets/app_cartao_pagina_filial.dart` | `nomeFilial`, `urlPublica`, `situacao` (`SituacaoPaginaFilial.panfleto`/`produtos`/`vazia`), `produtosNoAr`, `contaAtiva`, `qrCode` (null = carregando), `qrCodeFalhou`, `qrCodeAtivo` (`false` → `AppAvisoFilialForaDoAr`, RN80), `aoAbrir`, `aoCopiar`, `aoCompartilhar` | card da home por filial: nome, status com ícone ("No ar: panfleto" / "No ar: N produtos" / "Nada no ar"), aviso `alerta` "Sua página está fora do ar até a conta ser ativada." (RN35), link em `bodySmall`, QR Code (`AppImagemQrCode`, "QR Code da página da filial <nome>") e `OutlinedButton.icon` "Abrir página", "Copiar link", "Compartilhar link"; golden `pagina_filial_card` |
| `AppImagemQrCode` | `packages/core/lib/src/widgets/app_imagem_qr_code.dart` | `qrCode` (null = carregando), `falhou`, `descricao` (texto alternativo) | imagem do QR Code com lado `ladoQrCode`: carregando → `Esqueleto`; falha → "QR Code indisponível"; golden `links_componentes` |
| `AppCampoLinkItem` | `packages/core/lib/src/widgets/app_campo_link_item.dart` | `tipo` (`TipoLink`), `valor`, `jaTinhaLink`, `aoMudar`, `filialNoAr`, `habilitado` | chave "Link e QR Code deste produto"/"desta categoria" com ajuda (RN73); desligar um link já salvo troca a ajuda pelo aviso do QR Code impresso (outro texto com `filialNoAr` falso); golden `links_componentes` |
| `AppPainelLinkItem` | `packages/core/lib/src/widgets/app_painel_link_item.dart` | `item` (`ItemDoLink`), `nomeFilial`, `qrCode`, `qrCodeFalhou`, `contaAtiva`, `filialNoAr`, `incluirPreco`, `aoMudarPreco`, `aoAbrir`, `aoCopiar`, `aoCompartilhar`, `aoBaixar` (`DownloadLink`), `baixando` | corpo da tela "Link e QR Code": nome, "Filial X · Aberto N vezes", avisos, QR Code, endereço, ações e etiqueta A6 ("Incluir preço" só em produto). Download em andamento → spinner no botão e os demais travados; golden `links_painel_alertas` |
| `AppAvisoFilialForaDoAr` | `packages/core/lib/src/widgets/app_aviso_filial_fora_do_ar.dart` | — | `AppAviso(alerta)` do QR Code da filial desligado (RN80): cartão do Início, página QR Codes e tela do link |
| `AppCartaoQrCodeFilial` | `packages/core/lib/src/widgets/app_cartao_qr_code_filial.dart` | `ativo`, `aoMudar` (`null` = travado) | destaque da página QR Codes, com borda `primary`; desligado mostra `AppAvisoFilialForaDoAr`; golden `links_componentes` |
| `AppLinhaQrCode` | `packages/core/lib/src/widgets/app_linha_qr_code.dart` | `item` (`LinkFilialItemResponse`), `aoMudar` (`null` = travado), `aoTocar` | item da página QR Codes: nome, "<situação> · N acessos" e a chave; golden `links_componentes` |
| `AppBarraSecoes` | `packages/core/lib/src/widgets/app_barra_secoes.dart` | `secoes`, `secao`, `aoSelecionar` (posição em `secoes`) | menu de baixo do app e da web compacta (`NavigationBar`). Mede os rótulos com a fonte do aparelho: se algum não couber numa linha, todos os itens ficam só com o ícone; o nome continua no tooltip e no leitor de tela; golden `barra_secoes` |
| `AppFiltroPeriodo` | `packages/core/lib/src/widgets/app_filtro_periodo.dart` | `valor` (`PeriodoAcessos`), `aoMudar`, `hoje` | filtro do painel de acessos (RN53): `Wrap` de `ChoiceChip` "Hoje", "7 dias", "15 dias", "30 dias" (padrão) e "Personalizado" (ícone `date_range_outlined`; selecionado mostra "dd/mm – dd/mm"), que abre o `showDateRangePicker` de hoje − 5 anos até hoje, com "Cancelar"/"Aplicar"; mais de `PeriodoAcessos.maximoDias` (366) → `mostrarAviso` `alerta` "Escolha no máximo 366 dias." e o período não muda; golden `acessos_componentes` |
| `AppIndicadorNumero` | `packages/core/lib/src/widgets/app_indicador_numero.dart` | `rotulo`, `valor`, `apoio`; `AppIndicadorNumero.texto(texto:)` para valor já formatado | número de destaque em `Card`: rótulo `titleSmall`, valor `headlineSmall` na `primary` com `formatarInteiro` ("1.925") e apoio `bodySmall` `onSurfaceVariant` ("Últimos 30 dias"); `.texto` mostra o texto como veio (taxa "5,0%", "—" sem dado) |
| `AppGraficoAcessosDia` | `packages/core/lib/src/widgets/app_grafico_acessos_dia.dart` | `dias` (`AcessosDiaResponse`), `marcadores` (datas de início de panfleto), `mostrarCliques` (RN65) | **único widget que importa `fl_chart`** (app e web não dependem dele): linha `primary` com área `primary` a 12%, grade horizontal `outlineVariant`, até 6 rótulos `dd/mm` no eixo X, linha vertical tracejada `secondary` em cada início de panfleto + legenda "Novo panfleto", tooltip `inverseSurface` "dd/mm: N acessos", animação desligada; 1 dia só ("Hoje") → número `displaySmall` + "acessos em dd/mm"; `Semantics` "Acessos por dia, total N, maior dia dd/mm com M"; altura `alturaGrafico`. Com `mostrarCliques` e cliques no período: 2ª linha `tertiary` sem área, legenda "Acessos" / "Cliques no WhatsApp" (+ "Novo panfleto") em `Wrap`, tooltip "dd/mm: N acessos · C cliques", `Semantics` com ", cliques no WhatsApp C"; 1 dia só ganha "C cliques no WhatsApp" em `tertiary`; sem cliques, a série não é desenhada |
| `AppGraficoBarras` | `packages/core/lib/src/widgets/app_grafico_barras.dart` | `valores`, `rotulos` (um por barra), `descricao`, `passoRotulos` | barras verticais sem biblioteca (pico por hora/dia da semana): altura `alturaGraficoBarras`, barras `primary` e a maior em `secondary`, rótulos `labelSmall` a cada `passoRotulos`; `Semantics` "<descricao>: maior movimento em <rótulo>, com N acessos" |
| `AppRankingFiliais` | `packages/core/lib/src/widgets/app_ranking_filiais.dart` | `filiais` (`AcessosFilialResponse`), `mostrarCliques` | acessos por filial (RN54/RN57): nome, total formatado e `LinearProgressIndicator` proporcional à maior; filial excluída com `Chip` "Filial excluída" de borda e texto `AppCores.alerta` e barra `outline`; com `mostrarCliques`, linha `bodySmall` `onSurfaceVariant` "1.234 acessos · 52 cliques no WhatsApp" (ordem e barra seguem pelos acessos, RN65) |
| `AppCartaoAcessosPanfleto` | `packages/core/lib/src/widgets/app_cartao_acessos_panfleto.dart` | `item` (`AcessosPanfletoResponse`), `melhorMedia` | panfleto no bloco "Acessos durante o período do panfleto" (RN55/RN56): período "dd/mm a dd/mm" (vigente sem limite → "Desde dd/mm"; encerrado/excluído até `dataFimContagem`), situação "Vigente"/"Encerrado"/"Excluído", "N acessos · X por dia" (`formatarDecimal`) e selo `secondaryContainer` "Melhor média" |
| `AppTopicoSuporte` | `packages/core/lib/src/widgets/app_topico_suporte.dart` | `topico` (`TopicoSuporte`), `numero`, `inicialmenteAberto` | tópico da tela Suporte (`SuporteScreen` em app e web, aberta pelo ícone `help_outline` "Suporte" ao lado de Perfil): `Card` com `ExpansionTile`, ícone em `CircleAvatar` `primaryContainer`, título "N. <título>" em `titleMedium` e resumo `onSurfaceVariant`; aberto → "Passo a passo" numerado e quadro "Dicas" (`surfaceContainerHigh`, raio `bordaMd`, `lightbulb_outline` na primária). O conteúdo é a lista fixa `guiaSuporte` (`packages/core/lib/src/features/suporte/guia_suporte.dart`), na ordem da jornada: conta → perfil → filiais → categorias → produtos → panfletos → página → divulgar → problemas comuns; mudou um fluxo, atualize o guia; golden `suporte_componentes` |
| `mostrarAviso(...)` | `packages/core/lib/src/widgets/feedback.dart` | `TipoAviso.sucesso` / `erro` / `alerta` / `info`; opcionais `titulo`, `icone`, `duracao`, `rotuloAcao` + `aoAgir` | retorno de ação em SnackBar amigável: fundo `surfaceContainerLowest`, borda e ícone na cor do status, título amigável padrão ("Tudo certo!", "Ops, algo deu errado", "Atenção", "Para sua informação") e a mensagem |
| `AppAviso` | `packages/core/lib/src/widgets/app_aviso.dart` | `tipo`, `titulo`, `icone` | conteúdo do aviso (ícone + título + mensagem), usado pelo `mostrarAviso`; golden `avisos` |

> **Contrato de reuso**: cada plataforma implementa as próprias telas, com service, controller e validação em `packages/{app,web}/lib/src/features/<feature>/`. Toda `*_screen.dart` tem um único widget (Stateless ou Stateful com seu State) e nenhuma função retorna `Widget` (fora o `build`); widget auxiliar vai para arquivo próprio (verificado por `widgets_test.dart`). Widget que se repete ou tem o mesmo comportamento no app e na web vai para `packages/core/lib/src/widgets/` com prefixo `App` (com teste de widget + golden `componentes_app`) e entra nesta tabela; app e web sempre usam esse widget. Ele não carrega validação de formulário (recebe o `validador` por parâmetro) nem estado de tela. Identidade na tela só via `MarcaLogo`/`MarcaNome` e `AppMarca`.

---

## 6. Padrões de Feedback Canônicos

| Estado | Padrão canônico | Componente | Origem |
|---|---|---|---|
| Loading de lista/card | skeleton estático no formato do conteúdo (sem animação, para goldens estáveis); nunca spinner de tela inteira | `EsqueletoLista` / `Esqueleto` | [usuário] |
| Loading de ação | spinner dentro do botão que disparou (`CircularProgressIndicator` no `child`), botão com `onPressed: null` até terminar, sem duplo envio | `FilledButton` | [usuário] |
| Erro ao carregar | ícone na cor de erro, mensagem da `Falha` e botão "Tentar de novo" | `EstadoFalha` | [derivado] `resumo_inicio.dart` |
| Erro de validação | no próprio campo (`validator`/`errorText`), nunca em SnackBar; texto diz o que fazer ("Precisa ser maior que o promocional"). Validadores com `validatorless` e máscaras (telefone, CNPJ…) com `brasil_fields`, só em `app`/`web` (nunca no core) | `TextFormField` | [usuário] |
| Erro de envio (back-end recusou) | aviso de erro (`mostrarAviso`, borda e ícone vermelhos, título "Ops, algo deu errado") com a mensagem da `Falha`; quando a API manda o erro (`FalhaApi`), a mensagem é a da própria API (ex.: "E-mail ou senha incorretos.") | `mostrarAviso(tipo: TipoAviso.erro)` | [usuário] |
| Vazio | ícone na primária, título do que falta, orientação e ação principal ("Cadastrar filial") | `EstadoVazio` | [usuário] |
| Sucesso | aviso de sucesso (título "Tudo certo!") com mensagem curta ("Produto salvo"); salvar já publica (RN40), então não existe "rascunho salvo" | `mostrarAviso()` | [usuário] |
| Ação destrutiva | `AlertDialog` com título em pergunta, impacto descrito e botão vermelho que repete a ação ("Excluir filial"), mais "Cancelar". Nunca "desfazer" no lugar de confirmar | `confirmarExclusao` | [usuário] RN12/RN20 |

### 6.1 Padrões de formulário (derivados das regras de negócio)

| Regra | Padrão visual |
|---|---|
| RN09 (RNF09: produto em < 1 min) | campos obrigatórios primeiro (Nome, Categoria, Preço promocional), opcionais depois; teclado numérico em preço; foco segue para o próximo campo |
| RN21 | preço original ≤ promocional → erro no campo "Preço original" |
| RN24 / RN42 | data só com dia (`showDatePicker`, sem hora). `firstDate` = hoje no fuso da filial; data limite com `firstDate` = max(hoje, data de início) |
| RN26 | item vigente: campo "Data de início" desabilitado com texto de apoio explicando. Produto vencido: editável, com `AppAviso` de alerta "Produto vencido. Defina novas datas para publicar de novo." e o início liberado; mudar só a data limite recomeça hoje. Panfleto vencido e itens excluídos: sem edição |
| RN40 | botão principal diz "Publicar"/"Salvar" (salvar = publicar); sem "Salvar rascunho" |
| RN16 / RN17 | conflito de período e "defina a data limite do atual" aparecem como erro no campo de data, com a orientação |
| RN37 / RN43 | e-mail ou categoria repetidos → erro no próprio campo |
| RN36 | tela de login com texto de apoio "Esqueceu a senha? Fale com o suporte.", sem link de recuperação |
| Login | marca (`MarcaLogo` em `AppIcones.destaque` + `MarcaNome`), título "Entre no painel", campos E-mail (teclado de e-mail) e Senha (mínimo de 6 caracteres, botão mostrar/ocultar, "Entrar" no teclado envia). Ação principal é o `AppBotaoPrincipal` "Entrar" (exceção ao `FilledButton` pílula, decidida pelo usuário em 24/10/2026); spinner em `colorScheme.secondary` enquanto envia, com campos desabilitados. Abaixo, `TextButton` "Cadastre-se" alinhado à direita, em `primary`. Largura máx. `larguraMaximaFormulario` |
| Cadastro | aberto pelo "Cadastre-se" do login (push, `AppBar` "Crie sua conta" com voltar). Campos na ordem: Nome fantasia e Nome do responsável (obrigatórios, mínimo 2), E-mail, WhatsApp (com DDD) e CNPJ (obrigatórios, sem máscara), Senha (8 a 128 caracteres, com letra e número — mesma regra da API) e Confirmar senha, seguidos do `AppAceiteTermos` (obrigatório; os links abrem `/termos` e `/privacidade` da página pública pelo `LinkService*`; enviado como `aceiteTermos: true`). Botão "Cadastrar" no mesmo visual do "Entrar". Erros da API (`FalhaApi.campos`, 409 de e-mail no campo E-mail) aparecem embaixo do campo e somem quando o lojista edita o campo, com a mensagem geral em `mostrarAviso` vermelho. Sucesso abre a home e limpa a pilha. Largura máx. `larguraMaximaFormulario` |
| Filial | campos na ordem: Nome da filial (mínimo 2), CEP (máscara `00000-000`, 8 números), Rua ou avenida, Número, Complemento (opcional), Bairro, Cidade e UF. Ao completar o CEP, busca no ViaCEP (spinner no campo) e preenche rua, bairro, cidade e UF (nunca o complemento; campo vazio no ViaCEP não sobrescreve). CEP inexistente → erro no campo CEP; ViaCEP fora do ar → aviso `alerta` "CEP indisponível" para preencher à mão. Sem campo de fuso: o fuso vem da UF (`Uf.fuso`); erro de fuso da API aparece no campo UF. UF no app abre bottom sheet (`SeletorUf`, "SP · São Paulo"); na web, `AppCampoSelecao`. Botão "Salvar filial" (`AppBotaoPrincipal`). Erros da API no campo (`endereco.*` vira o campo do endereço) e mensagem geral em aviso de erro (ex.: 409 limite do plano) |
| Entrada no painel (sessão e filial) | `InicioSessaoScreen` é a raiz: restaura a sessão do cache (sem sessão → login), lista as filiais com skeleton e decide: 0 → "Cadastre sua filial" sem voltar; 1 → home com ela em uso; 2+ → "Escolha a filial". Falha → `EstadoFalha`; 401 → encerra a sessão e volta ao login |
| Seção Filiais | lista de `AppCartaoFilial` com "Nova filial" no topo; "Usar esta filial" troca a filial em uso; excluir pede `confirmarExclusao` (RN12) e a única filial não pode ser excluída; excluir a filial em uso com 2+ restantes leva à escolha de filial |
| Seção Início | app e web: três `Card` com número em `headlineSmall` — Filiais (tamanho da lista do `FiliaisController`), Panfletos no ar e Produtos no ar (soma dos vigentes de todas as filiais, lida do `total` de `GET .../panfletos` e `GET .../produtos` com `situacao=VIGENTE&porPagina=1`, 2 requisições por filial). Recarrega a cada vez que a seção abre e quando a lista de filiais muda; enquanto as filiais carregam → `EsqueletoLista`; falha → `EstadoFalha` |
| Seção Panfletos | panfletos vigentes e agendados da filial em uso (`AppCartaoPanfleto`, por data de início) com "Novo panfleto" no topo; sem panfletos → `EstadoVazio` com a ação "Novo panfleto"; vigente sem data limite → texto orientando definir a data antes de agendar (RN17); excluir pede `confirmarExclusao` "Excluir este panfleto?" |
| Formulário de panfleto | `AppCampoImagem` (obrigatória no cadastro; > 10 MB recusada no campo) + Data de início e Data limite (`AppCampoData`, opcionais; sem início começa hoje, sem limite vale até ser excluído). Vigente: início bloqueado com dica (RN26). Data limite já salva não pode ser removida. Cadastro = `POST` multipart (imagem + datas); edição = `PATCH` só das datas alteradas e `PUT /imagem` se trocou a imagem. Erros com campo da API no próprio campo; `PANFLETO_PERIODO_SOBREPOSTO` (RN16) em aviso de erro com o período do panfleto em conflito ("Ele conflita com o panfleto de dd/mm/aaaa a dd/mm/aaaa.", vindo de `FalhaApi.detalhes`); `PANFLETO_ATUAL_SEM_DATA_LIMITE` (RN17) em aviso de alerta "Defina a data limite". Se as datas salvarem e a troca de imagem falhar, a lista já recebe as datas novas e o formulário fica aberto com o aviso de erro. Calendário em pt-BR (`flutter_localizations`) |
| Seção Produtos | produtos vigentes, agendados e vencidos da filial em uso (todas as páginas de 100), agrupados por categoria com o nome da categoria em `titleMedium`; categorias e produtos em ordem alfabética (RN30), com os vencidos no fim de cada categoria; o toque abre a edição, inclusive dos vencidos (RN26). No topo, "Novo produto" (`AppBotaoPrincipal`) e "Categorias" (`OutlinedButton.icon`), que abre a tela de categorias e, ao voltar, recarrega os produtos. Sem categorias → `EstadoVazio` "Crie a primeira categoria" com "Nova categoria" (RN19); com categorias e sem produtos → "Categorias" no topo + `EstadoVazio` com "Novo produto". Excluir produto pede `confirmarExclusao` "Excluir <nome>?" |
| Categorias | tela própria (push, `AppBar` "Categorias") com `AppCartaoCategoria` e "Nova categoria" no topo; vazia → `EstadoVazio` com "Nova categoria". Formulário com um campo "Nome da categoria" (até 80) e "Salvar categoria"; serve para criar e renomear. Com o link de categoria liberado, a tela se chama "Editar categoria" e ganha `AppCampoLinkItem`. Nome repetido (`CATEGORIA_JA_EXISTE`, RN43) aparece no campo. Excluir pede `confirmarExclusao` "Excluir a categoria <nome>?" com o aviso dos vencidos (RN20) quando houver; recusa da API vira aviso de erro |
| Formulário de produto | campos na ordem: Nome (até 120), Categoria (`AppCampoSelecao`), Preço promocional (obrigatório, > 0), Preço original (opcional, maior que o promocional → erro no campo, RN21), Quantidade (até 40), Descrição (até 500), Observação (até 200), Foto (`AppCampoImagem` quadrada, opcional, > 10 MB recusada no campo, com "Remover imagem"), Data de início e Data limite (`AppCampoData`, como no panfleto; a data limite pode ser removida). Preços com `CentavosInputFormatter(moeda: true)` do `brasil_fields`, enviados em centavos. Cadastro = `POST` JSON (sem foto) ou multipart (com foto no campo `foto`); edição = `PATCH` só dos campos alterados (opcional apagado vai como `null`), depois `PUT /foto` se trocou ou `DELETE /foto` se removeu. Vigente: início bloqueado com dica (RN26). Vencido: aviso no topo e datas liberadas (RN26). Erros da API no próprio campo (`PRECO_ORIGINAL_INVALIDO`, `DATA_*`, `IMAGEM_*` e `campos`); demais (ex.: `LIMITE_DO_PLANO_ATINGIDO`) em aviso de erro. Se o `PATCH` salvar e a foto falhar, a lista já recebe o produto atualizado |
| Perfil | aberto pelo ícone `person_outline` "Perfil" (`AppBar` da home no app e na web compacta; rodapé do menu lateral na web). Carrega `GET /painel/lojista` e `GET /painel/lojista/identidade` juntos (falha em qualquer um → `EstadoFalha`). **Dados da loja** primeiro: E-mail (só leitura, desabilitado), Nome fantasia (2 a 120, vem do lojista), Nome do responsável (2 a 120), WhatsApp (máscara de celular; a API devolve `+55…`, exibido sem o DDI e enviado só com dígitos) e CNPJ (obrigatório, nunca nulo, máscara alfanumérica do cadastro). Depois **Identidade visual** (vale para todas as filiais): `AppLogoIdentidade` + "Trocar logo" (`image_picker`, galeria; spinner dentro do botão desabilitado; > 10 MB recusada antes do envio; 413/422 em aviso de erro) — **sem cores** (U15: as cores ficam na aba Aparência da seção Página). Um único "Salvar" (`AppBotaoPrincipal`) faz `PATCH /painel/lojista` e, se der certo, `PATCH /painel/lojista/identidade` com o mesmo nome fantasia e `sePanfleto` (as chaves de cor são omitidas do JSON para não apagar as cores da aparência). Erros de campo da API no próprio campo; demais (ex.: 403 `LOJISTA_DESATIVADO`) em aviso de erro. No fim, separado por `Divider`, "Sair do painel" (`TextButton.icon`) com `confirmar` "Sair do painel?" |
| Seção Página | item "Página" no menu (app e web), da filial em uso. `AppBotaoPrincipal` "Publicar" no topo (desabilitado sem mudanças de ordem **nem** de aparência, ou com a conta bloqueada; spinner ao publicar; sucesso → "Página publicada. Ela atualiza em até 1 minuto."; falha → aviso de erro com a mensagem da API). Publicar, em etapas (T7): uploads/remoções do logo e da foto do banner → `PATCH /painel/lojista/pagina` (só o que mudou) → `PUT` da estrutura (se a ordem mudou); para na primeira falha, o que gravou vira salvo e o resto continua pendente. **App: sempre abas "Montar" / "Aparência" / "Prévia"**; **web: em ≥ 840 (expandido) abas "Montar" / "Aparência" com a prévia sempre à direita**, abaixo disso as 3 abas (D12). "Montar": `AppEditorCategoria` por categoria (vigentes e agendados), arrastar ou ações semânticas; tocar num produto busca o produto completo (spinner no cartão; falha → aviso de erro) e abre o formulário de produto; salvar grava **só o produto** e atualiza o item no editor e na prévia (troca de categoria → fim da nova categoria), sem publicar a ordem pendente (U17, T9); sem categorias → `EstadoVazio` "Crie categorias e produtos para montar a página" com "Ir para Produtos"; com só panfleto em exibição → `AppAviso(info)` "A página está mostrando só o panfleto. A ordem vale quando não houver panfleto vigente ou quando a chave estiver desligada no Perfil.". 403 `LOJISTA_DESATIVADO` → `AppAviso(alerta)` "Conta desativada: a página não pode ser alterada." e edição desligada |
| Aparência | aba da seção Página (RN46–RN48), por lojista. **Banner**: `SwitchListTile` "Mostrar banner"; ligado → "Cor do banner" (`AppSeletorCor`), "Logo do banner" (`AppCampoImagem` quadrada, com remover; > 10 MB recusada antes), "Nome do banner" (até 120) e `AppCampoCampanha` (descrição até 280). Desligar esconde os campos e mantém os valores. **Categorias**: "Mostrar nome da categoria"; ligado → "Cor do nome da categoria". **Cores**: primária, secundária, texto, texto suave, fundo do cartão, fundo da página, neutra e texto sobre cor, cada uma com o padrão como ajuda ("Vazio usa o padrão #…"); cor incompleta → erro no campo e a edição não muda. **Aplicativo da loja** (RN67, RN68; entre Categorias e Cores): só aparece com alguma loja liberada pela API, com um `AppCampoTexto` opcional por loja liberada ("Link na Google Play", "Link na App Store"); link fora do formato da loja → erro no campo, prévia sem o botão e "Publicar" desabilitado; 403 `FUNCIONALIDADE_NAO_LIBERADA` → recarrega a página e mostra o aviso de erro. Cada mudança vai para a aparência em edição (prévia ao vivo); nada é salvo antes de "Publicar" |
| Prévia | `AppPreviaPagina` com a ordem e a aparência **em edição** (sem salvar, D10), incluindo logo/foto do banner escolhidos e ainda não enviados; agendados sem diferença visual; volta ao salvo ao publicar ou descartar |
| Link no cadastro | produto e categoria (RN73): `AppCampoLinkItem` antes do botão de salvar, só depois de a API confirmar a liberação; carregando ou com falha, a chave não aparece e o cadastro segue normal. `linkAtivo` só vai se mudou. Ligou agora → a tela "Link e QR Code" abre no lugar do formulário. 403 `FUNCIONALIDADE_NAO_LIBERADA` → aviso de erro, a chave some e o texto digitado fica |
| Tela Link e QR Code | push a partir do cadastro, do menu do cartão ou da página QR Codes: `AppPainelLinkItem`. "Abrir" usa `urlAbertaPeloPainel` (RN50). QR Code de 512 px na tela e 2048 px no PNG baixado; arquivos `qrcode-<item>.png/.svg` e `etiqueta-<item>.pdf`. Web: o navegador baixa direto; app: bottom sheet "Salvar no aparelho" / "Compartilhar arquivo" |
| Seção QR Codes | último item do menu, só com alguma liberação (RN82); o menu usa a posição em `HomeController.secoes`, nunca `SecaoPainel.index`. Da filial em uso: `AppCartaoQrCodeFilial` sempre no topo, "Ativar todos"/"Desativar todos" (com `confirmar`), busca por nome (Enter ou ícone), Categorias e Produtos em `AppLinhaQrCode` e "Carregar mais". Desligar a filial pede `confirmar`; desligar um item não. Só a linha em andamento trava; falha volta a chave e avisa. 403 → aviso e recarrega a liberação; sem ela, volta ao Início |
| Descartar as mudanças? | sair da seção Página (menu, Perfil ou voltar do Android) com ordem ou aparência não publicadas abre `confirmar` "Descartar as mudanças?" / "As mudanças ainda não foram publicadas." com "Descartar" e "Continuar editando" (D11); descartar volta ordem **e** aparência ao salvo |
| Chave mostrar só o panfleto | no formulário da filial, depois da UF: `SwitchListTile` "Mostrar só o panfleto na página" / "Vale só para esta filial. Sem panfleto vigente, a página mostra os produtos.", salvo pelo mesmo "Salvar filial" (`sePanfleto` no `POST`/`PATCH /painel/filiais`, RN44); desabilitado enquanto salva. O Perfil não tem mais a chave |
| Formulário de panfleto (PDF) | campo "Imagem ou PDF do panfleto" com "Escolher imagem" (`image_picker`) e "Escolher PDF" (`file_picker`, só `.pdf`); ajuda "JPEG, PNG ou WebP até 10 MB, ou PDF de 1 página até 2 MB."; PDF > 2 MB recusado no campo antes do envio ("O PDF pode ter até 2 MB. Exporte o PDF otimizado para web e tente de novo."); erros `PDF_*` e `IMAGEM_*` da API no campo; edição de panfleto PDF mostra o estado PDF com o nome do arquivo |
| Seção Início (Suas páginas) | depois dos três números, título "Suas páginas" (`titleMedium`) e um `AppCartaoPaginaFilial` por filial, na ordem da lista de filiais (contagens de `ResumoPainel.porFilial`, sem requisição a mais; QR Code baixado uma vez por filial de `GET /painel/filiais/:id/qrcode`). "Copiar link" → aviso "Link copiado"; "Compartilhar link" → folha do sistema com "Confira as ofertas de <nome> - <filial>: <url>"; na web sem compartilhar do navegador, copia e avisa "Link copiado" (D16). Falha ao carregar identidade/lojista → `EstadoFalha` só nesse bloco. Web expandido: 2 cards por linha |
| Status "desativado" | banner fixo no topo com `AppCores.alerta` ("Conta desativada: somente consulta") e ações de criar/editar/excluir desabilitadas (não escondidas) |
| RN12 / RN20 | textos de confirmação: filial → "Panfleto, categorias e produtos desta filial também serão excluídos."; categoria com vencidos → "Os produtos vencidos desta categoria também serão excluídos." |
| RNF05 | imagem: tipo e tamanho conferidos antes do envio, com erro no campo |
| Valores | preço em pt-BR (`R$ 9,90`); datas `dd/mm/aaaa` no painel, "válido até dd/mm" na listagem |

---

## 7. Acessibilidade Visual (RNF10)

- **Contraste mínimo**: WCAG AA 4.5:1. Garantido por `AppTheme.contraste` para primária, secundária, erro e superfície (testado em `app_theme_test.dart`).
- **Texto alternativo**: toda imagem tem `semanticLabel` (logo, foto de produto, panfleto). Skeleton anuncia "Carregando".
- **Foco visível**: borda de 2 px na primária em campos; foco padrão do Material nos botões.
- **Touch targets**: mínimo 48×48 (`AppLayout.alvoMinimo`).
- **Cor nunca sozinha**: erro tem ícone ou texto além da cor.
- **Reduced motion**: sem animações decorativas; skeleton é estático.

---

## 8. Governança

- **Verificação automática** (`packages/core/test/arquitetura/design_system_test.dart`, roda no `melos run test`). Varre `packages/app/lib`, `packages/web/lib` e `lib/` e reprova:
  - cor literal;
  - número solto em `EdgeInsets`, `SizedBox`, raio, `elevation:` e `size:`;
  - `TextStyle(`, `fontSize:` e `fontFamily:`;
  - tema escuro;
  - breakpoint literal;
  - `MediaQuery.of(...).size`.
- **Goldens**: todo padrão do core tem golden (`componentes_tema`, `padroes_feedback`, `marca_logo_nome`, `pagina_previa`, `pagina_campanha`, `pagina_editor`, `pagina_filial_card`, `links_componentes`, `links_painel_alertas`, `barra_secoes`). `pagina_previa` é a referência visual da página pública React (cabeçalho padrão, cores exatas, banner com foto/descrição/vazio, grade sem nome de categoria, 10 cores distintas, panfleto e vazio). Tela nova tem golden por classe de tamanho relevante. Versione só `goldens/ci/`.
- **Promover token/componente novo ao global**: via `/agent-spec-generate-design` ou enriquecimento desta skill; token novo entra em `packages/core/lib/src/theme/` + esta seção 2 + regra no teste, se proibir um literal.
- **Decisões transversais com trade-off real**: candidatas a ADR (tag `ui`) via `/agent-spec-adr-create`.
- **Débitos aceitos**:
  - app no tablet ainda sem `NavigationRail` (ver 3.2);
  - `MarcaLogo(altura:)` recebe número, então use `AppIcones.*`.

---

## 9. Decisões (árvore — auditável)

| Eixo | Escolha | Alternativas consideradas | Origem |
|---|---|---|---|
| 1 · Fundações — tipografia | fonte do sistema | Inter como asset; Poppins como asset; fonte por marca (white-label, removido em 26/10/2026) | [usuário] |
| 1 · Fundações — forma | suave e plana (raio 12, pílula, sem sombra) | bem arredondado; reto e denso; padrão M3 | [usuário] |
| 1 · Fundações — cores e espaço | cores fixas do Tabloide em `AppCores` (`primaria`/`secundaria` + status); escala 4 pt | cores por marca no build (white-label, removido em 26/10/2026 a pedido do usuário) | [derivado] |
| 2 · Biblioteca de componentes | só tema no `ThemeData` (Material puro) + padrões de feedback no core | kit `Ds*` obrigatório; híbrido; pacote `tabloide_ui` | [usuário] |
| 3 · Layout | classes do Material 3 (600 / 840) | corte único em 1024; coluna única; 5 breakpoints | [usuário] |
| 4 · Tema | só claro, escuro removido | manter sem usar; escuro como débito; seguir o SO | [usuário] |
| 5 · Feedback — loading | skeleton em lista, spinner em ação | spinner centralizado; barra linear; skeleton em tudo | [usuário] |
| 5 · Feedback — ações | dialog para confirmar, SnackBar para retorno, erro no campo | bottom sheet; dialog + banner; desfazer | [usuário] |
| Reuso entre plataformas | cada plataforma tem as próprias telas (mesmo parecidas); core só guarda widgets de padrões entre features diferentes | formulário compartilhado no core; widget de formulário sem validação no core | [usuário] 23/10/2026 |
| Garantia | teste de conformidade + CLAUDE.md + goldens | só documentação; `custom_lint`; teste + golden por componente | [usuário] |
