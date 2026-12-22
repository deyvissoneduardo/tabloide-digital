import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabloide_core/tabloide_core.dart';

import '../../helpers/montar.dart';

Widget _noFormulario(GlobalKey<FormState> chave, Widget campo) =>
    montarComMarca(
      SizedBox(
        width: 360,
        child: Form(key: chave, child: campo),
      ),
    );

void main() {
  group('Funcionalidade: campo de texto', () {
    testWidgets(
      'Cenário: Dado o campo, então mostra rótulo e ícone, repassa o que é digitado e valida com o validador recebido',
      (tester) async {
        final chave = GlobalKey<FormState>();
        final texto = TextEditingController();
        addTearDown(texto.dispose);
        final digitados = <String>[];
        await tester.pumpWidget(
          _noFormulario(
            chave,
            AppCampoTexto(
              controller: texto,
              rotulo: 'E-mail',
              icone: Icons.email_outlined,
              aoMudar: digitados.add,
              validador: (v) => (v ?? '').isEmpty ? 'Informe o e-mail' : null,
            ),
          ),
        );

        expect(find.text('E-mail'), findsOneWidget);
        expect(find.byIcon(Icons.email_outlined), findsOneWidget);
        expect(chave.currentState!.validate(), isFalse);
        await tester.pump();
        expect(find.text('Informe o e-mail'), findsOneWidget);

        await tester.enterText(find.byType(TextFormField), 'a@b.com');
        expect(texto.text, 'a@b.com');
        expect(digitados, ['a@b.com']);
      },
    );

    testWidgets(
      'Cenário: Dado uma ajuda, então ela aparece abaixo do campo e dá lugar ao erro',
      (tester) async {
        final texto = TextEditingController();
        addTearDown(texto.dispose);
        Widget campo({String? erro}) => _noFormulario(
          GlobalKey<FormState>(),
          AppCampoTexto(
            controller: texto,
            rotulo: 'Link',
            icone: Icons.link,
            ajuda: 'Ex.: https://…',
            erro: erro,
          ),
        );

        await tester.pumpWidget(campo());
        expect(find.text('Ex.: https://…'), findsOneWidget);

        await tester.pumpWidget(campo(erro: 'Link inválido'));
        await tester.pumpAndSettle();
        expect(find.text('Link inválido'), findsOneWidget);
        expect(find.text('Ex.: https://…'), findsNothing);
      },
    );

    testWidgets(
      'Cenário: Dado um erro vindo de fora (API), então ele aparece no campo mesmo sem validador',
      (tester) async {
        final texto = TextEditingController();
        addTearDown(texto.dispose);
        await tester.pumpWidget(
          _noFormulario(
            GlobalKey<FormState>(),
            AppCampoTexto(
              controller: texto,
              rotulo: 'E-mail',
              icone: Icons.email_outlined,
              erro: 'Este e-mail já está cadastrado.',
            ),
          ),
        );

        expect(find.text('Este e-mail já está cadastrado.'), findsOneWidget);
      },
    );

    testWidgets(
      'Cenário: Dado um campo de várias linhas com limite, então ele aceita quebra de linha, corta no limite e mostra o contador',
      (tester) async {
        final texto = TextEditingController();
        addTearDown(texto.dispose);
        await tester.pumpWidget(
          _noFormulario(
            GlobalKey<FormState>(),
            AppCampoTexto(
              controller: texto,
              rotulo: 'Mensagem',
              icone: Icons.chat_outlined,
              teclado: TextInputType.multiline,
              acao: TextInputAction.newline,
              minimoLinhas: 3,
              maximoLinhas: 6,
              maximoCaracteres: 10,
            ),
          ),
        );

        await tester.enterText(find.byType(TextFormField), 'Oi\ntudo bem?');
        await tester.pump();

        expect(texto.text, 'Oi\ntudo be');
        expect(find.text('10/10'), findsOneWidget);
        final campo = tester.widget<TextField>(find.byType(TextField));
        expect((campo.minLines, campo.maxLines), (3, 6));
      },
    );

    testWidgets(
      'Cenário: Dado formatadores recebidos, quando digito, então o texto passa por eles',
      (tester) async {
        final texto = TextEditingController();
        addTearDown(texto.dispose);
        await tester.pumpWidget(
          _noFormulario(
            GlobalKey<FormState>(),
            AppCampoTexto(
              controller: texto,
              rotulo: 'WhatsApp',
              icone: Icons.phone_outlined,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ),
        );

        await tester.enterText(find.byType(TextFormField), '(11) 98765-4321');

        expect(texto.text, '11987654321');
      },
    );

    testWidgets('Cenário: Dado o campo desabilitado, então não aceita edição', (
      tester,
    ) async {
      final texto = TextEditingController();
      addTearDown(texto.dispose);
      await tester.pumpWidget(
        _noFormulario(
          GlobalKey<FormState>(),
          AppCampoTexto(
            controller: texto,
            rotulo: 'E-mail',
            icone: Icons.email_outlined,
            habilitado: false,
          ),
        ),
      );

      expect(
        tester.widget<TextFormField>(find.byType(TextFormField)).enabled,
        isFalse,
      );
    });
  });

  group('Funcionalidade: campo de senha', () {
    testWidgets(
      'Cenário: Dado a senha oculta, quando toco em "Mostrar senha", então ela aparece e o botão vira "Ocultar senha"',
      (tester) async {
        final texto = TextEditingController();
        addTearDown(texto.dispose);
        await tester.pumpWidget(
          _noFormulario(
            GlobalKey<FormState>(),
            AppCampoSenha(controller: texto, rotulo: 'Senha'),
          ),
        );
        bool oculta() =>
            tester.widget<EditableText>(find.byType(EditableText)).obscureText;

        expect(oculta(), isTrue);
        await tester.tap(find.byTooltip('Mostrar senha'));
        await tester.pump();
        expect(oculta(), isFalse);
        expect(find.byTooltip('Ocultar senha'), findsOneWidget);
      },
    );

    testWidgets(
      'Cenário: Dado um erro da API e o envio pelo teclado, então o erro aparece e o envio chama a ação',
      (tester) async {
        final texto = TextEditingController();
        addTearDown(texto.dispose);
        final enviados = <String>[];
        await tester.pumpWidget(
          _noFormulario(
            GlobalKey<FormState>(),
            AppCampoSenha(
              controller: texto,
              rotulo: 'Senha',
              erro: 'Senha fraca.',
              acao: TextInputAction.done,
              aoEnviar: enviados.add,
            ),
          ),
        );

        expect(find.text('Senha fraca.'), findsOneWidget);
        await tester.enterText(find.byType(TextFormField), 'Teste1234');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        expect(enviados, ['Teste1234']);
      },
    );
  });

  group('Funcionalidade: campo de texto só leitura', () {
    testWidgets(
      'Cenário: Dado um campo só leitura com sufixo, quando toco, então não abre teclado e aviso quem chamou',
      (tester) async {
        final texto = TextEditingController();
        addTearDown(texto.dispose);
        var toques = 0;
        await tester.pumpWidget(
          _noFormulario(
            GlobalKey<FormState>(),
            AppCampoTexto(
              controller: texto,
              rotulo: 'UF',
              icone: Icons.flag_outlined,
              somenteLeitura: true,
              aoTocar: () => toques++,
              sufixo: const Icon(Icons.arrow_drop_down),
            ),
          ),
        );

        await tester.tap(find.byType(TextFormField));
        await tester.enterText(find.byType(TextFormField), 'SP');

        expect(toques, greaterThanOrEqualTo(1));
        expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);
        expect(
          tester.widget<EditableText>(find.byType(EditableText)).readOnly,
          isTrue,
        );
      },
    );
  });
}
