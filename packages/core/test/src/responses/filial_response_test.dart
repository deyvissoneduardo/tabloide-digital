import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_core/tabloide_core.dart';
import 'package:tabloide_core/testing.dart';

Map<String, Object?> corpoFilial({
  Object? complemento = 'Loja 2',
  bool sePanfleto = false,
  Map<String, Object?> whatsapp = const {
    'whatsapp': null,
    'whatsappMensagem': null,
  },
}) => {
  ...whatsapp,
  'id': '0192f0b4-7d3f-7c21-8e4b-2d3e4f5a6b02',
  'nome': 'Centro',
  'endereco': {
    'cep': '13010111',
    'logradouro': 'Rua das Flores',
    'numero': '120',
    'complemento': ?complemento,
    'bairro': 'Centro',
    'cidade': 'Campinas',
    'uf': 'SP',
  },
  'fusoHorario': 'America/Sao_Paulo',
  'codigoPublico': 'k7Qm2xPa',
  'urlPublica': 'https://tabloide.app/f/k7Qm2xPa',
  'criadaEm': '2026-10-18T13:05:00.000Z',
  'atualizadaEm': '2026-10-18T13:05:00.000Z',
  'sePanfleto': sePanfleto,
};

void main() {
  group('Funcionalidade: ler e enviar filial', () {
    test('Cenário: Dado o corpo 200 da API, quando leio, então todos os campos viram tipos do Dart', () {
      expect(FilialResponse.fromJson(corpoFilial()), filialFake);
    });

    for (final (caso, valor) in [('ausente', null), ('vazio', '')]) {
      test(
        'Cenário: Dado o complemento $caso, quando leio, então ele fica nulo',
        () {
          final filial = FilialResponse.fromJson(
            corpoFilial(complemento: valor),
          );

          expect(filial.endereco.complemento, isNull);
        },
      );
    }

    test('Cenário: Dado um corpo sem campo obrigatório, quando leio, então lança FormatException', () {
      expect(
        () => FilialResponse.fromJson({...corpoFilial()}..remove('nome')),
        throwsFormatException,
      );
      expect(
        () => FilialResponse.fromJson({
          ...corpoFilial(),
          'endereco': {'cep': '1'},
        }),
        throwsFormatException,
      );
    });

    test('Cenário: Dado um pedido de filial, quando converto, então gero o corpo da API e omito o complemento vazio', () {
      const pedido = FilialRequest(
        nome: 'Centro',
        endereco: Endereco(
          cep: '13010-111',
          logradouro: 'Rua das Flores',
          numero: '120',
          bairro: 'Centro',
          cidade: 'Campinas',
          uf: 'SP',
        ),
        fusoHorario: 'America/Sao_Paulo',
      );

      expect(pedido.toJson(), {
        'nome': 'Centro',
        'endereco': {
          'cep': '13010-111',
          'logradouro': 'Rua das Flores',
          'numero': '120',
          'bairro': 'Centro',
          'cidade': 'Campinas',
          'uf': 'SP',
        },
        'fusoHorario': 'America/Sao_Paulo',
        'sePanfleto': false,
        'whatsapp': null,
        'whatsappMensagem': null,
      });
    });

    test('Cenário: Dado sePanfleto true no corpo, quando leio, então a filial liga a chave (RN44)', () {
      expect(
        FilialResponse.fromJson(corpoFilial(sePanfleto: true)).sePanfleto,
        isTrue,
      );
    });

    for (final (caso, valor) in [('ausente', null), ('texto', 'sim')]) {
      test(
        'Cenário: Dado sePanfleto $caso, quando leio, então lança FormatException',
        () {
          final corpo = {...corpoFilial()}..remove('sePanfleto');
          if (valor != null) corpo['sePanfleto'] = valor;

          expect(() => FilialResponse.fromJson(corpo), throwsFormatException);
        },
      );
    }

    test('Cenário: Dado o pedido com a chave ligada, quando converto, então envio sePanfleto true (RN44)', () {
      const pedido = FilialRequest(
        nome: 'Centro',
        endereco: Endereco(
          cep: '13010111',
          logradouro: 'Rua das Flores',
          numero: '120',
          bairro: 'Centro',
          cidade: 'Campinas',
          uf: 'SP',
        ),
        fusoHorario: 'America/Sao_Paulo',
        sePanfleto: true,
      );

      expect(pedido.toJson()['sePanfleto'], isTrue);
    });

    group('WhatsApp da filial (RN62)', () {
      test('Cenário: Dado o corpo com número e mensagem, quando leio, então a filial guarda os dois', () {
        final filial = FilialResponse.fromJson(
          corpoFilial(
            whatsapp: {
              'whatsapp': '+5511987654321',
              'whatsappMensagem': 'Oi, quero saber do panfleto.',
            },
          ),
        );

        expect(filial.whatsapp, '+5511987654321');
        expect(filial.whatsappMensagem, 'Oi, quero saber do panfleto.');
      });

      test('Cenário: Dado o corpo com os dois nulos, quando leio, então a filial fica sem WhatsApp e com a mensagem padrão', () {
        final filial = FilialResponse.fromJson(corpoFilial());

        expect(filial.whatsapp, isNull);
        expect(filial.whatsappMensagem, isNull);
      });

      test('Cenário: Dado uma resposta antiga sem as chaves, quando leio, então a filial é lida sem WhatsApp', () {
        final filial = FilialResponse.fromJson(corpoFilial(whatsapp: const {}));

        expect(filial, filialFake);
        expect(filial.whatsapp, isNull);
      });

      test('Cenário: Dado o pedido sem número, quando converto, então envio whatsapp e whatsappMensagem nulos para limpar', () {
        final json = FilialRequest(
          nome: 'Centro',
          endereco: filialFake.endereco,
          fusoHorario: 'America/Sao_Paulo',
        ).toJson();

        expect(json, containsPair('whatsapp', null));
        expect(json, containsPair('whatsappMensagem', null));
      });

      test('Cenário: Dado o pedido com número e mensagem, quando converto, então envio os dois', () {
        final pedido = FilialRequest(
          nome: 'Centro',
          endereco: filialFake.endereco,
          fusoHorario: 'America/Sao_Paulo',
          whatsapp: '+5511987654321',
          whatsappMensagem: 'Oi!',
        );

        expect(pedido.toJson(), containsPair('whatsapp', '+5511987654321'));
        expect(pedido.toJson(), containsPair('whatsappMensagem', 'Oi!'));
        expect(
          pedido,
          isNot(
            FilialRequest(
              nome: 'Centro',
              endereco: filialFake.endereco,
              fusoHorario: 'America/Sao_Paulo',
              whatsapp: '+5511987654321',
            ),
          ),
        );
      });
    });

    test('Cenário: Dado os fusos do Brasil, quando busco pelo id, então acho o fuso ou nulo', () {
      expect(FusoHorario.doId('America/Manaus'), FusoHorario.manaus);
      expect(FusoHorario.doId('Europe/Lisbon'), isNull);
    });
  });
}
