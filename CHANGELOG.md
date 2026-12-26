# Changelog

Todas as mudanças relevantes do painel do lojista do Tabloide Digital (app e web) ficam registradas aqui.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e as versões seguem as tags do repositório.

## [Não lançado]

### Adicionado
- **Link e QR Code por produto e por categoria (RN72–RN78):** com a função liberada, o cadastro ganha a chave "Link e QR Code". A tela do link mostra o QR Code e os acessos, com abrir, copiar, compartilhar, baixar em PNG ou SVG e etiqueta A6 em PDF, com preço opcional no produto.
- **Página "QR Codes" (RN79–RN82):** item novo do menu, visível só com a função liberada, para ligar e desligar o QR Code da filial, das categorias e dos produtos, um a um ou todos de uma vez, com busca por nome.
- **Alerta de filial fora do ar (RN80):** aparece no Início, na página "QR Codes" e na tela do link quando o QR Code da filial está desligado.

### Alterado
- A lista de produtos mostra também os vencidos, no fim de cada categoria, e cada produto ganha um selo: "Em vigência", "Agendado" ou "Vencido".
- Produtos vencidos podem ser editados: com novas datas, voltam a vigentes ou agendados, com o mesmo link e QR Code (RN26). Depende da API com a mesma mudança.
- Com o link de categoria liberado, "Renomear categoria" passa a "Editar categoria".
- O menu de baixo mostra só os ícones quando algum rótulo não cabe numa linha (tela estreita ou fonte ampliada).

### Corrigido
- A tela "Link e QR Code" não oferece mais a etiqueta de categoria excluída, que a API recusa.
- A tela "Link e QR Code" avisa quando a categoria está sem ofertas ou foi excluída.
- Ao desligar um link com o QR Code da filial desligado, o aviso diz que a página da filial está fora do ar.
- No cadastro, a ajuda ao desligar um link considera o QR Code da filial desligado.

## [0.0.3] - 2026-12-09

### Adicionado
- **WhatsApp por filial (RN62):** a seção "WhatsApp da página" no formulário da filial tem o número com DDD (opcional) e uma mensagem inicial de até 500 caracteres, com o botão "Restaurar texto padrão". A validação é a mesma da API, e o cartão da filial mostra um ícone quando ela tem número.
- **Botão de WhatsApp na prévia da página (RN63):** botão verde fixo no canto da prévia, visível durante a rolagem, que abre o `wa.me` com a mensagem da filial ou a padrão. Ele aparece também quando a página mostra o panfleto. O clique feito no painel não conta como acesso.
- **Cliques no WhatsApp no painel de acessos (RN65):** indicadores de cliques e taxa de clique, uma linha de cliques no gráfico por dia e cliques no ranking de filiais. Sem nenhuma filial com WhatsApp, o painel mostra uma dica para cadastrar o número.
- **Painel de acessos na home do lojista.**
- **Aceite dos Termos de Uso e da Política de Privacidade no cadastro (RN59).**
- **Tela de suporte** com guia do painel.
- **Firebase:** analytics de telas e eventos e Crashlytics para falhas de API.

### Alterado
- O perfil passou a formatar o WhatsApp com a mesma função do core usada nas filiais.
- O campo de texto do design system aceita várias linhas e limite de caracteres.

### Interno
- Agents de Flutter, QA mobile e code review.
- Comentários desnecessários removidos do código.

## [0.0.2] - 2026-11-04

### Adicionado
- **Seção Página** no app e na web, com a chave do panfleto e o PDF do panfleto.
- **Aba Aparência** da página: banner, grade, 10 cores e edição de produto pelo editor.
- Prévia da página com o mesmo visual da página pública.
- Foto do produto tirada pela câmera.

### Alterado
- A chave "mostrar só o panfleto" saiu do Perfil e passou a ser de cada filial (RN44).
- Identidade do Tabloide Digital aplicada no app e na web: logo, ícones e splash.

### Interno
- `vercel.json` versionado com o rewrite da SPA.

## [0.0.1] - 2026-10-26

### Adicionado
- Cadastro do lojista, com máscaras de WhatsApp e CNPJ.
- Login com sessão persistida e botão sair.
- Gestão de filiais, com busca de CEP.
- Perfil com os dados da loja.
- Panfletos com vigência.
- Categorias e produtos, com foto opcional.
- Resumo do início com dados da API, somando todas as filiais.
- Widgets `App*` compartilhados entre app e web e o design system documentado.

### Removido
- White-label: a identidade do Tabloide Digital passou a ser fixa.

[0.0.3]: https://github.com/deyvissoneduardo/tabloide-digital/compare/0.0.2...0.0.3
[0.0.2]: https://github.com/deyvissoneduardo/tabloide-digital/compare/0.0.1...0.0.2
[0.0.1]: https://github.com/deyvissoneduardo/tabloide-digital/releases/tag/0.0.1
