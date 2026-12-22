import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_core/tabloide_core.dart';

Map<String, Object?> corpoResumoAcessos({Object? pico}) => {
  'intervalo': {'inicio': '2026-10-11', 'fim': '2026-11-09'},
  'total': 1840,
  'porFilial': [
    {'filialId': 'f1', 'nome': 'Centro', 'excluida': false, 'total': 1210},
    {'filialId': 'f3', 'nome': 'Loja antiga', 'excluida': true, 'total': 0},
  ],
  'porDia': [
    {'data': '2026-10-11', 'total': 41},
    {'data': '2026-10-12', 'total': 0},
  ],
  'iniciosPanfleto': [
    {'data': '2026-10-20', 'filialId': 'f1'},
  ],
  'pico':
      pico ??
      {
        'disponivel': true,
        'minimo': 100,
        'porHora': List.filled(24, 5),
        'porDiaSemana': [210, 190, 200, 230, 310, 400, 300],
      },
};

void main() {
  group('Funcionalidade: ler o resumo de acessos', () {
    test('Cenário: Dado o corpo com cliques no WhatsApp, quando leio, então guardo os cliques do total, de cada filial e de cada dia (RN65)', () {
      final corpo = corpoResumoAcessos()
        ..['cliquesWhatsapp'] = 52
        ..['taxaCliqueWhatsapp'] = 4.2
        ..['porFilial'] = [
          {
            'filialId': 'f1',
            'nome': 'Centro',
            'excluida': false,
            'total': 1210,
            'cliquesWhatsapp': 40,
          },
        ]
        ..['porDia'] = [
          {'data': '2026-10-11', 'total': 41, 'cliquesWhatsapp': 2},
        ];

      final resumo = ResumoAcessosResponse.fromJson(corpo);

      expect(resumo.cliquesWhatsapp, 52);
      expect(resumo.taxaCliqueWhatsapp, 4.2);
      expect(resumo.porFilial.single.cliquesWhatsapp, 40);
      expect(resumo.porDia.single.cliquesWhatsapp, 2);
    });

    test('Cenário: Dado uma taxa inteira ou nula, quando leio, então a taxa vira double ou fica nula', () {
      final inteira = ResumoAcessosResponse.fromJson(
        corpoResumoAcessos()..['taxaCliqueWhatsapp'] = 150,
      );
      final nula = ResumoAcessosResponse.fromJson(
        corpoResumoAcessos()..['taxaCliqueWhatsapp'] = null,
      );

      expect(inteira.taxaCliqueWhatsapp, 150.0);
      expect(nula.taxaCliqueWhatsapp, isNull);
    });

    test('Cenário: Dado uma API antiga sem os campos de cliques, quando leio, então os cliques valem 0 e a taxa fica nula', () {
      final resumo = ResumoAcessosResponse.fromJson(corpoResumoAcessos());

      expect(resumo.cliquesWhatsapp, 0);
      expect(resumo.taxaCliqueWhatsapp, isNull);
      expect(resumo.porFilial.map((f) => f.cliquesWhatsapp), [0, 0]);
      expect(resumo.porDia.map((d) => d.cliquesWhatsapp), [0, 0]);
    });

    test('Cenário: Dado o corpo 200 da API, quando leio, então todos os campos viram tipos do Dart', () {
      final resumo = ResumoAcessosResponse.fromJson(corpoResumoAcessos());

      expect(resumo.inicio, DateTime(2026, 10, 11));
      expect(resumo.fim, DateTime(2026, 11, 9));
      expect(resumo.total, 1840);
      expect(resumo.porFilial.map((f) => (f.nome, f.excluida, f.total)), [
        ('Centro', false, 1210),
        ('Loja antiga', true, 0),
      ]);
      expect(resumo.porDia.map((d) => (d.data, d.total)), [
        (DateTime(2026, 10, 11), 41),
        (DateTime(2026, 10, 12), 0),
      ]);
      expect(resumo.iniciosPanfleto.single.data, DateTime(2026, 10, 20));
      expect(resumo.pico.disponivel, isTrue);
      expect(resumo.pico.porHora, hasLength(24));
      expect(resumo.pico.porDiaSemana!.first, 210);
    });

    test('Cenário: Dado o pico indisponível, quando leio, então os vetores ficam nulos', () {
      final resumo = ResumoAcessosResponse.fromJson(
        corpoResumoAcessos(
          pico: {
            'disponivel': false,
            'minimo': 100,
            'porHora': null,
            'porDiaSemana': null,
          },
        ),
      );

      expect(resumo.pico.disponivel, isFalse);
      expect(resumo.pico.minimo, 100);
      expect(resumo.pico.porHora, isNull);
      expect(resumo.pico.porDiaSemana, isNull);
    });

    test('Cenário: Dado um vetor de horas com tamanho errado, quando leio, então recebo FormatException', () {
      expect(
        () => ResumoAcessosResponse.fromJson(
          corpoResumoAcessos(
            pico: {
              'disponivel': true,
              'minimo': 100,
              'porHora': List.filled(23, 1),
              'porDiaSemana': List.filled(7, 1),
            },
          ),
        ),
        throwsFormatException,
      );
    });

    test('Cenário: Dado um corpo sem intervalo, quando leio, então recebo FormatException', () {
      expect(
        () => ResumoAcessosResponse.fromJson({'total': 1}),
        throwsFormatException,
      );
    });

    for (final (nome, valor, android, ios) in <(String, Object?, int?, int?)>[
      ('das duas lojas', {'android': 42, 'ios': 0}, 42, 0),
      ('só do Android', {'android': 42}, 42, null),
      ('só do iOS', {'ios': 17}, null, 17),
    ]) {
      test(
        'Cenário: Dado cliques $nome, quando leio, então só a loja enviada tem número (RN71)',
        () {
          final cliques = ResumoAcessosResponse.fromJson(
            corpoResumoAcessos()..['cliquesLojasApp'] = valor,
          ).cliquesLojasApp;

          expect(cliques?.android, android);
          expect(cliques?.ios, ios);
        },
      );
    }

    for (final (nome, valor) in <(String, Object?)>[
      ('null', null),
      ('vazio', <String, Object?>{}),
      ('de outro tipo', 5),
    ]) {
      test(
        'Cenário: Dado cliquesLojasApp $nome, quando leio, então não há cliques para mostrar',
        () {
          expect(
            ResumoAcessosResponse.fromJson(
              corpoResumoAcessos()..['cliquesLojasApp'] = valor,
            ).cliquesLojasApp,
            isNull,
          );
        },
      );
    }

    test('Cenário: Dado uma API antiga sem cliquesLojasApp, quando leio, então não há cliques para mostrar', () {
      expect(
        ResumoAcessosResponse.fromJson(corpoResumoAcessos()).cliquesLojasApp,
        isNull,
      );
    });
  });
}
