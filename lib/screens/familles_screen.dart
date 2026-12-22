import 'package:material_ui/material_ui.dart';

import '../models/famille.dart';
import '../database/database_helper.dart';

// Écran de gestion des familles de produits.
class FamillesScreen extends StatefulWidget {
  // Familles récupérées depuis la base de données.
  final List<Famille> familles;

  const FamillesScreen({super.key, required this.familles});

  @override
  State<FamillesScreen> createState() => _FamillesScreenState();
}

// État et fonctionnement de l'écran.
class _FamillesScreenState extends State<FamillesScreen> {
  // Récupère le texte saisi dans le formulaire.
  final TextEditingController controleurFamille = TextEditingController();

  // Liste des familles affichées.
  late List<Famille> famillesLocales;

  // Initialisation de l'écran.
  @override
  void initState() {
    super.initState();

    // Copie les familles reçues dans la liste locale.
    famillesLocales = List.from(widget.familles);
  }

  // Libération du contrôleur.
  @override
  void dispose() {
    controleurFamille.dispose();
    super.dispose();
  }

  // Recharge les familles depuis SQLite.
  Future<void> actualiserFamilles() async {
    DatabaseHelper gestionnaire = DatabaseHelper();

    List<Famille> resultat = await gestionnaire.listerFamilles();

    if (!mounted) return;

    setState(() {
      famillesLocales = resultat;
    });
  }

  // Enregistre une nouvelle famille.
  Future<void> enregistrerFamille() async {
    String nom = controleurFamille.text.trim();

    // Vérifie que le nom n'est pas vide.
    if (nom.isEmpty) {
      return;
    }

    try {
      DatabaseHelper gestionnaire = DatabaseHelper();

      // Insère la famille dans SQLite.
      await gestionnaire.ajouterFamille(nom);

      controleurFamille.clear();

      // Actualise l'affichage.
      await actualiserFamilles();

      // Ferme le formulaire.
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (erreur) {
     debugPrint('Erreur lors de l\'ajout de la famille : $erreur');
    }
  }

  // Affiche le formulaire d'ajout.
  void afficherFormulaire() {
    controleurFamille.clear();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Nouvelle famille'),
          content: TextField(
            controller: controleurFamille,
            decoration: const InputDecoration(
              labelText: 'Nom de la famille',
              hintText: 'Exemple : Fruits et légumes',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: enregistrerFamille,
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );
  }

  // Construit l'interface de l'écran.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes familles de produits'),
        backgroundColor: Colors.green,
      ),
      body: famillesLocales.isEmpty
          ? const Center(child: Text('Aucune famille enregistrée'))
          : ListView.builder(
              itemCount: famillesLocales.length,
              itemBuilder: (context, index) {
                Famille famille = famillesLocales[index];

                return ListTile(
                  leading: const Icon(Icons.category),
                  title: Text(famille.nomFamille),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: afficherFormulaire,
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
    );
  }
}
