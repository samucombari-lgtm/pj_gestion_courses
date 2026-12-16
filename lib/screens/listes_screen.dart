import 'package:material_ui/material_ui.dart';

import '../models/liste_courses.dart';
import '../database/database_helper.dart';
import 'contenu_liste_screen.dart';

class ListesScreen extends StatefulWidget {
  const ListesScreen({super.key});

  @override
  State<ListesScreen> createState() => _ListesScreenState();
}

class _ListesScreenState extends State<ListesScreen> {
  // Gérer le texte saisi dans le formulaire
  final TextEditingController controleurNom = TextEditingController();

  // Contenir les listes récupérées depuis SQLite
  List<ListeCourses> listes = [];

  // Accéder à la base de données
  final DatabaseHelper gestionnaire = DatabaseHelper();

  // Charger les listes au démarrage de l'écran
  @override
  void initState() {
    super.initState();
    actualiserListes();
  }

  // Libérer le contrôleur lorsque l'écran est fermé
  @override
  void dispose() {
    controleurNom.dispose();
    super.dispose();
  }

  // Récupérer les listes depuis SQLite
  Future<void> actualiserListes() async {
    List<ListeCourses> resultat = await gestionnaire.listerListes();

    if (!mounted) return;

    setState(() {
      listes = resultat;
    });
  }

  // Ajouter une nouvelle liste
  Future<void> enregistrerListe() async {
    String nom = controleurNom.text.trim();

    // Vérifier que le nom n'est pas vide
    if (nom.isEmpty) {
      return;
    }

    try {
      await gestionnaire.ajouterListe(nom);

      controleurNom.clear();

      await actualiserListes();

      if (!mounted) return;

      Navigator.pop(context);
    } catch (erreur) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la création : $erreur')),
      );
    }
  }

  // Afficher le formulaire de création
  void afficherFormulaire() {
    controleurNom.clear();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Nouvelle liste'),
          content: TextField(
            controller: controleurNom,
            maxLength: 100,
            decoration: const InputDecoration(
              labelText: 'Nom de la liste',
              hintText: 'Ex : Courses de la semaine',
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
              onPressed: enregistrerListe,
              child: const Text('Créer'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes listes'),
        backgroundColor: Colors.green,
      ),

      body: listes.isEmpty
          ? const Center(child: Text('Aucune liste enregistrée'))
          : ListView.builder(
              itemCount: listes.length,
              itemBuilder: (context, index) {
                ListeCourses liste = listes[index];

                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: const Icon(
                      Icons.shopping_cart,
                      color: Colors.green,
                    ),

                    title: Text(liste.nomListe),

                    subtitle: Text('Créée le ${liste.dateCreation}'),

                    trailing: Text(liste.statutListe),

                    // Ouvrir le contenu de la liste au clic
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ContenuListeScreen(
                            idListe: liste.idListe!,
                            nomListe: liste.nomListe,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),

      // Bouton pour créer une liste
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: afficherFormulaire,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
