import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_core/tabloide_core.dart';

void main() {
  group('Funcionalidade: converter o WhatsApp entre a API e o campo', () {
    for (final (salvo, campo) in [
      ('+5511987654321', '(11) 98765-4321'),
      ('5511987654321', '(11) 98765-4321'),
      ('11987654321', '(11) 98765-4321'),
      ('+551134567890', '(11) 34567-890'),
      (null, ''),
      ('', ''),
    ]) {
      test(
        'Cenário: Dado o número salvo "$salvo", quando preencho o campo, então vejo "$campo"',
        () {
          expect(whatsappParaCampo(salvo), campo);
        },
      );
    }

    for (final (campo, enviado) in [
      ('(11) 98765-4321', '+5511987654321'),
      ('(11) 3456-7890', '+551134567890'),
      ('', null),
      ('  ', null),
    ]) {
      test(
        'Cenário: Dado o campo "$campo", quando salvo, então envio $enviado',
        () {
          expect(whatsappDoCampo(campo), enviado);
        },
      );
    }

    test('Cenário: Dado a mensagem padrão, então ela é o mesmo texto da API (contrato)', () {
      expect(
        mensagemWhatsappPadrao,
        'Olá! Vi as ofertas no tabloide digital e gostaria de mais informações.',
      );
      expect(whatsappMensagemMax, 500);
    });
  });
}
