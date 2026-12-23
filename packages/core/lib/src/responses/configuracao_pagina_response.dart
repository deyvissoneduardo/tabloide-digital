import 'package:tabloide_core/src/features/pagina/models/cor_pagina.dart';

final class ConfiguracaoPaginaResponse {
  const ConfiguracaoPaginaResponse({
    this.banner = const BannerResponse(),
    this.exibirNomeCategoria = true,
    this.cores = const CoresPaginaResponse(),
    this.lojasApp = const LojasAppResponse(),
  });

  factory ConfiguracaoPaginaResponse.fromJson(Object? json) => switch (json) {
    {
          'banner': final Object banner,
          'exibirNomeCategoria': final bool exibirNomeCategoria,
          'cores': final Object cores,
        } &&
        final Map<dynamic, dynamic> mapa =>
      ConfiguracaoPaginaResponse(
        banner: BannerResponse.fromJson(banner),
        exibirNomeCategoria: exibirNomeCategoria,
        cores: CoresPaginaResponse.fromJson(cores),
        lojasApp: LojasAppResponse.fromJson(mapa['lojasApp']),
      ),
    _ => throw const FormatException(
      'Configuração da página fora do formato esperado',
    ),
  };

  static const padrao = ConfiguracaoPaginaResponse();

  final BannerResponse banner;

  final bool exibirNomeCategoria;

  final CoresPaginaResponse cores;

  final LojasAppResponse lojasApp;

  ConfiguracaoPaginaResponse copiar({
    BannerResponse? banner,
    bool? exibirNomeCategoria,
    CoresPaginaResponse? cores,
    LojasAppResponse? lojasApp,
  }) => ConfiguracaoPaginaResponse(
    banner: banner ?? this.banner,
    exibirNomeCategoria: exibirNomeCategoria ?? this.exibirNomeCategoria,
    cores: cores ?? this.cores,
    lojasApp: lojasApp ?? this.lojasApp,
  );

  @override
  bool operator ==(Object other) =>
      other is ConfiguracaoPaginaResponse &&
      other.banner == banner &&
      other.exibirNomeCategoria == exibirNomeCategoria &&
      other.cores == cores &&
      other.lojasApp == lojasApp;

  @override
  int get hashCode => Object.hash(banner, exibirNomeCategoria, cores, lojasApp);

  @override
  String toString() =>
      'ConfiguracaoPaginaResponse(banner: $banner, '
      'exibirNomeCategoria: $exibirNomeCategoria, cores: $cores, '
      'lojasApp: $lojasApp)';
}

/// Links do aplicativo do lojista nas lojas oficiais (RN67, RN68).
final class LojasAppResponse {
  const LojasAppResponse({
    this.android = const LojaAppResponse(),
    this.ios = const LojaAppResponse(),
  });

  /// Nunca lança: a API antiga não manda a chave, e sem ela nada é liberado.
  factory LojasAppResponse.fromJson(Object? json) => switch (json) {
    final Map<dynamic, dynamic> mapa => LojasAppResponse(
      android: LojaAppResponse.fromJson(mapa['android']),
      ios: LojaAppResponse.fromJson(mapa['ios']),
    ),
    _ => const LojasAppResponse(),
  };

  final LojaAppResponse android;

  final LojaAppResponse ios;

  bool get algumaLiberada => android.liberado || ios.liberado;

  @override
  bool operator ==(Object other) =>
      other is LojasAppResponse && other.android == android && other.ios == ios;

  @override
  int get hashCode => Object.hash(android, ios);

  @override
  String toString() => 'LojasAppResponse(android: $android, ios: $ios)';
}

final class LojaAppResponse {
  const LojaAppResponse({this.liberado = false, this.url});

  factory LojaAppResponse.fromJson(Object? json) => switch (json) {
    {'liberado': true, 'url': final String url} => LojaAppResponse(
      liberado: true,
      url: url,
    ),
    {'liberado': true} => const LojaAppResponse(liberado: true),
    _ => const LojaAppResponse(),
  };

  final bool liberado;

  final String? url;

  /// Link que vira botão na página: só com a loja liberada (RN69).
  String? get urlVisivel => liberado ? url : null;

  @override
  bool operator ==(Object other) =>
      other is LojaAppResponse &&
      other.liberado == liberado &&
      other.url == url;

  @override
  int get hashCode => Object.hash(liberado, url);

  @override
  String toString() => 'LojaAppResponse(liberado: $liberado, url: $url)';
}

final class BannerResponse {
  const BannerResponse({
    this.exibir = false,
    this.nome,
    this.urlLogo,
    this.campanha,
  });

  factory BannerResponse.fromJson(Object? json) => switch (json) {
    {
      'exibir': final bool exibir,
      'nome': final String? nome,
      'urlLogo': final String? urlLogo,
      'campanha': final Object? campanha,
    } =>
      BannerResponse(
        exibir: exibir,
        nome: nome,
        urlLogo: urlLogo,
        campanha: campanha == null ? null : CampanhaResponse.fromJson(campanha),
      ),
    _ => throw const FormatException('Banner fora do formato esperado'),
  };

  final bool exibir;

  final String? nome;

  final String? urlLogo;

  final CampanhaResponse? campanha;

  @override
  bool operator ==(Object other) =>
      other is BannerResponse &&
      other.exibir == exibir &&
      other.nome == nome &&
      other.urlLogo == urlLogo &&
      other.campanha == campanha;

  @override
  int get hashCode => Object.hash(exibir, nome, urlLogo, campanha);

  @override
  String toString() =>
      'BannerResponse(exibir: $exibir, nome: $nome, urlLogo: $urlLogo, '
      'campanha: $campanha)';
}

sealed class CampanhaResponse {
  const CampanhaResponse();

  factory CampanhaResponse.fromJson(Object? json) => switch (json) {
    {'tipo': 'FOTO', 'urlFoto': final String urlFoto} => CampanhaFoto(urlFoto),
    {'tipo': 'DESCRICAO', 'descricao': final String descricao} =>
      CampanhaDescricao(descricao),
    _ => throw const FormatException('Campanha fora do formato esperado'),
  };
}

final class CampanhaFoto extends CampanhaResponse {
  const CampanhaFoto(this.urlFoto);

  final String urlFoto;

  @override
  bool operator ==(Object other) =>
      other is CampanhaFoto && other.urlFoto == urlFoto;

  @override
  int get hashCode => Object.hash(CampanhaFoto, urlFoto);

  @override
  String toString() => 'CampanhaFoto($urlFoto)';
}

final class CampanhaDescricao extends CampanhaResponse {
  const CampanhaDescricao(this.descricao);

  final String descricao;

  @override
  bool operator ==(Object other) =>
      other is CampanhaDescricao && other.descricao == descricao;

  @override
  int get hashCode => Object.hash(CampanhaDescricao, descricao);

  @override
  String toString() => 'CampanhaDescricao($descricao)';
}

final class CoresPaginaResponse {
  const CoresPaginaResponse({
    this.primaria,
    this.secundaria,
    this.texto,
    this.textoSuave,
    this.fundoCartao,
    this.fundoPagina,
    this.neutra,
    this.sobreCor,
    this.fundoBanner,
    this.categoria,
  });

  factory CoresPaginaResponse.fromJson(Object? json) => switch (json) {
    {
      'primaria': final String? primaria,
      'secundaria': final String? secundaria,
      'texto': final String? texto,
      'textoSuave': final String? textoSuave,
      'fundoCartao': final String? fundoCartao,
      'fundoPagina': final String? fundoPagina,
      'neutra': final String? neutra,
      'sobreCor': final String? sobreCor,
      'fundoBanner': final String? fundoBanner,
      'categoria': final String? categoria,
    } =>
      CoresPaginaResponse(
        primaria: primaria,
        secundaria: secundaria,
        texto: texto,
        textoSuave: textoSuave,
        fundoCartao: fundoCartao,
        fundoPagina: fundoPagina,
        neutra: neutra,
        sobreCor: sobreCor,
        fundoBanner: fundoBanner,
        categoria: categoria,
      ),
    _ => throw const FormatException(
      'Cores da página fora do formato esperado',
    ),
  };

  final String? primaria;

  final String? secundaria;

  final String? texto;

  final String? textoSuave;

  final String? fundoCartao;

  final String? fundoPagina;

  final String? neutra;

  final String? sobreCor;

  final String? fundoBanner;

  final String? categoria;

  String? operator [](CorPagina cor) => switch (cor) {
    CorPagina.primaria => primaria,
    CorPagina.secundaria => secundaria,
    CorPagina.texto => texto,
    CorPagina.textoSuave => textoSuave,
    CorPagina.fundoCartao => fundoCartao,
    CorPagina.fundoPagina => fundoPagina,
    CorPagina.neutra => neutra,
    CorPagina.sobreCor => sobreCor,
    CorPagina.fundoBanner => fundoBanner,
    CorPagina.categoria => categoria,
  };

  CoresPaginaResponse com(CorPagina cor, String? valor) {
    String? v(CorPagina c) => c == cor ? valor : this[c];
    return CoresPaginaResponse(
      primaria: v(CorPagina.primaria),
      secundaria: v(CorPagina.secundaria),
      texto: v(CorPagina.texto),
      textoSuave: v(CorPagina.textoSuave),
      fundoCartao: v(CorPagina.fundoCartao),
      fundoPagina: v(CorPagina.fundoPagina),
      neutra: v(CorPagina.neutra),
      sobreCor: v(CorPagina.sobreCor),
      fundoBanner: v(CorPagina.fundoBanner),
      categoria: v(CorPagina.categoria),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CoresPaginaResponse &&
      CorPagina.values.every((c) => other[c] == this[c]);

  @override
  int get hashCode =>
      Object.hashAll([for (final c in CorPagina.values) this[c]]);

  @override
  String toString() =>
      'CoresPaginaResponse(${[for (final c in CorPagina.values) '${c.name}: ${this[c]}'].join(', ')})';
}
