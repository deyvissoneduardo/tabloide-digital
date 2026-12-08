import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:tabloide_app/tabloide_app.dart';

Widget bootstrap({required String baseUrl}) =>
    MultiProvider(
      providers: providersCore(
        baseUrl: baseUrl,
        servicos: providersApp(),
        registroErros: RegistroErrosCrashlytics(),
      ),
      child: const PainelApp(),
    );

Future<void> prepararPlataforma() => configurarCrashlytics();
