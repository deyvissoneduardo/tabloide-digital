import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_app/tabloide_app.dart';

void main() {
  group('Funcionalidade: links das lojas de aplicativos (RN68)', () {
    const android = 'https://play.google.com/store/apps/details?id=br.com.loja';
    const ios = 'https://apps.apple.com/br/app/loja/id123456789';

    test('Cenário: Dado nenhum link, então não há erro (campo opcional)', () {
      expect(erroLinkAndroid(null), isNull);
      expect(erroLinkIos(null), isNull);
    });

    test('Cenário: Dado o link oficial de cada loja, então não há erro', () {
      expect(erroLinkAndroid(android), isNull);
      expect(erroLinkIos(ios), isNull);
    });

    for (final (nome, link) in [
      ('sem https', 'http://play.google.com/store/apps/details?id=a'),
      ('de outro site', 'https://exemplo.com/store/apps/details?id=a'),
      (
        'com o domínio oficial como prefixo de outro',
        'https://play.google.com.exemplo.com/store/apps/a',
      ),
      ('com espaço', '$android x'),
      ('com aspas', '$android"'),
      ('sem o aplicativo', 'https://play.google.com/store/apps/'),
      ('da outra loja', ios),
    ]) {
      test('Cenário: Dado um link do Android $nome, então há erro', () {
        expect(erroLinkAndroid(link), contains('Google Play'));
      });
    }

    for (final (nome, link) in [
      ('sem https', 'http://apps.apple.com/br/app/x'),
      (
        'com o domínio oficial como prefixo de outro',
        'https://apps.apple.com.exemplo.com/br/app/x',
      ),
      ('com quebra de linha', '$ios\nx'),
      ('sem o aplicativo', 'https://apps.apple.com/'),
      ('da outra loja', android),
    ]) {
      test('Cenário: Dado um link do iOS $nome, então há erro', () {
        expect(erroLinkIos(link), contains('App Store'));
      });
    }

    test('Cenário: Dado um link no limite de tamanho, então vale; com 1 caractere a mais, há erro', () {
      final noLimite = ios.padRight(maxLinkLojaApp, 'a');

      expect(erroLinkIos(noLimite), isNull);
      expect(erroLinkIos('${noLimite}a'), isNotNull);
    });
  });
}
