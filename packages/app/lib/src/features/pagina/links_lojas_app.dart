const maxLinkLojaApp = 500;

final _googlePlay = RegExp(
  r'^https:\/\/play\.google\.com\/store\/apps\/[^\s"<>\\]+$',
);

final _appStore = RegExp(r'^https:\/\/apps\.apple\.com\/[^\s"<>\\]+$');

bool _valido(RegExp formato, String link) =>
    link.length <= maxLinkLojaApp && formato.hasMatch(link);

/// Mesmas regras da API (RN68). Sem link não há erro: o campo é opcional.
String? erroLinkAndroid(String? link) =>
    link == null || _valido(_googlePlay, link)
    ? null
    : 'Cole o link do aplicativo na Google Play '
          '(https://play.google.com/store/apps/…).';

String? erroLinkIos(String? link) => link == null || _valido(_appStore, link)
    ? null
    : 'Cole o link do aplicativo na App Store (https://apps.apple.com/…).';
