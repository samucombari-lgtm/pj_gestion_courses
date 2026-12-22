
import 'package:material_ui/material_ui.dart';

import 'models/famille.dart';
import 'database/database_helper.dart';
import 'screens/accueil_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  List<Famille> familles = [];

  try {
    DatabaseHelper gestionnaire = DatabaseHelper();
    familles = await gestionnaire.listerFamilles();
  } catch (erreur) {
    // Afficher l'erreur dans la console pendant le débogage.
    debugPrint('Erreur lors de la lecture des familles : $erreur');
  }

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AccueilScreen(familles: familles),
    ),
  );
}
