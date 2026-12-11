import 'package:material_ui/material_ui.dart';

import 'database/database_helper.dart';

// Point d'entrée de l'application
Future<void> main() async {
  // Initialiser Flutter avant d'utiliser ses fonctionnalités
  // comme rootBundle pour lire notre fichier SQL.
  WidgetsFlutterBinding.ensureInitialized();

  try {
    DatabaseHelper gestionnaire = DatabaseHelper();

    List<Map<String, Object?>> familles = await gestionnaire.listerFamilles();

    print(familles);
  } catch (erreur) {
    // Afficher le message si une erreur survient.
    print('Erreur lors de la lecture des familles : $erreur');
  }

  // Lancer l'interface graphique de l'application.
  runApp(const MainApp());
}

// Classe principale de notre application Flutter.
class MainApp extends StatelessWidget {
  const MainApp({super.key});

  // Construire l'interface graphique.
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      // Écran affiché au démarrage.
      home: Scaffold(
        // Afficher un texte au centre de l'écran.
        body: Center(child: Text('Hello World!')),
      ),
    );
  }
}
