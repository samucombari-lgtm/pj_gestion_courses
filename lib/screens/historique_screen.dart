import 'package:material_ui/material_ui.dart';

import '../models/liste_courses.dart';
import '../database/database_helper.dart';
import 'contenu_liste_screen.dart';

// Écran permettant de consulter les listes de courses terminées
class HistoriqueScreen extends StatefulWidget {
  const HistoriqueScreen({super.key});

  @override
  State<HistoriqueScreen> createState() => _HistoriqueScreenState();
}

class _HistoriqueScreenState extends State<HistoriqueScreen> {
  // Gestionnaire de la base de données
  final DatabaseHelper gestionnaire = DatabaseHelper();

  // Listes de courses terminées
  List<ListeCourses> listesTerminees = [];

  // Indique si les données sont en cours de chargement
  bool chargement = true;

  @override
  void initState() {
    super.initState();
    actualiserHistorique();
  }

  // Récupérer les listes terminées depuis SQLite
  Future<void> actualiserHistorique() async {
    try {
      List<ListeCourses> resultat =
          await gestionnaire.listerListesTerminees();

      if (!mounted) return;

      setState(() {
        listesTerminees = resultat;
        chargement = false;
      });
    } catch (erreur) {
      if (!mounted) return;

      setState(() {
        chargement = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de charger l\'historique.'),
        ),
      );
    }
  }

  // Ouvrir le contenu d'une liste terminée
  void ouvrirListe(ListeCourses liste) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ContenuListeScreen(
          idListe: liste.idListe!,
          nomListe: liste.nomListe,
          statutListe: liste.statutListe,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),

      body: chargement
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : listesTerminees.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 70,
                        color: Colors.green,
                      ),
                      SizedBox(height: 15),
                      Text(
                        'Aucune liste terminée',
                        style: TextStyle(fontSize: 18),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: listesTerminees.length,
                  itemBuilder: (context, index) {
                    ListeCourses liste = listesTerminees[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.shopping_basket,
                          color: Colors.green,
                        ),
                        title: Text(liste.nomListe),
                        subtitle: const Text('Liste terminée'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          ouvrirListe(liste);
                        },
                      ),
                    );
                  },
                ),
    );
  }
}