import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:tabloide_front/bootstrap/bootstrap.dart';
import 'package:tabloide_front/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await prepararPlataforma();
  } on Object catch (erro) {
    debugPrint(
      'Firebase indisponível, painel segue sem analytics e crashlytics: $erro',
    );
  }

  const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:3000/v1',
  );

  runApp(bootstrap(baseUrl: baseUrl));
}
