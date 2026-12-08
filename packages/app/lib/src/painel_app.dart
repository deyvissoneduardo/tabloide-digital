import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tabloide_app/src/features/filiais/inicio_sessao_screen.dart';
import 'package:tabloide_core/tabloide_core.dart';

class PainelApp extends StatelessWidget {
  const PainelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppMarca.nome,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.claro(),
      themeMode: ThemeMode.light,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      navigatorObservers: [
        ObservadorAnalytics(
          context.read<Analytics>(),
          nomeDaRaiz: 'inicio_sessao',
        ),
      ],
      home: const InicioSessaoScreen(),
    );
  }
}
