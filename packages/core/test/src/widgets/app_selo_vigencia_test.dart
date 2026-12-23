import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_core/tabloide_core.dart';

import '../../helpers/montar.dart';

void main() {
  group('Funcionalidade: selo de vigência', () {
    for (final (situacao, rotulo, cor) in [
      (SituacaoVigencia.vigente, 'Em vigência', AppCores.sucesso),
      (SituacaoVigencia.agendado, 'Agendado', AppCores.info),
      (SituacaoVigencia.vencido, 'Vencido', AppCores.erro),
    ]) {
      testWidgets(
        'Cenário: Dado a situação ${situacao.codigo}, então mostra "$rotulo" na cor dela',
        (tester) async {
          await tester.pumpWidget(
            montarComMarca(AppSeloVigencia(situacao: situacao)),
          );

          expect(tester.widget<Text>(find.text(rotulo)).style?.color, cor);
          expect(tester.widget<Chip>(find.byType(Chip)).side?.color, cor);
        },
      );
    }
  });
}
