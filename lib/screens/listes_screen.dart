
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
  // Gérer le texte saisi dans les formulaires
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
      if (!mounted) return;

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

  // Afficher le formulaire de modification d'une liste
  void afficherModification(ListeCourses liste) {
    // Charger le nom actuel dans le champ
    controleurNom.text = liste.nomListe;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Modifier la liste'),
          content: TextField(
            controller: controleurNom,
            maxLength: 100,
            decoration: const InputDecoration(
              labelText: 'Nom de la liste',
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
              onPressed: () {
                enregistrerModification(liste.idListe!);
              },
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );
  }

  // Enregistrer le nouveau nom de la liste
  Future<void> enregistrerModification(int idListe) async {
    String nouveauNom = controleurNom.text.trim();

    if (nouveauNom.isEmpty) {
      return;
    }

    try {
      int resultat = await gestionnaire.modifierListe(
        idListe,
        nouveauNom,
      );

      if (!mounted) return;

      Navigator.pop(context);

      await actualiserListes();

      if (!mounted) return;

      if (resultat == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('La liste n’a pas pu être modifiée.'),
          ),
        );
      }
    } catch (erreur) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la modification : $erreur'),
        ),
      );
    }
  }

  // Demander confirmation avant de terminer une liste
  Future<void> confirmerTerminerListe(ListeCourses liste) async {
    bool? confirmation = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Terminer la liste'),
          content: Text(
            'Voulez-vous vraiment terminer "${liste.nomListe}" ?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Terminer'),
            ),
          ],
        );
      },
    );

    // Ne rien faire si l'utilisateur annule
    if (!mounted || confirmation != true) {
      return;
    }

    await terminerListe(liste.idListe!);
  }

  // Modifier le statut d'une liste dans SQLite
  Future<void> terminerListe(int idListe) async {
    try {
      int resultat = await gestionnaire.terminerListe(idListe);

      if (!mounted) return;

      // Actualiser les listes pour afficher le nouveau statut
      await actualiserListes();

      if (!mounted) return;

      String message = resultat > 0
          ? 'Liste terminée avec succès.'
          : 'La liste n’a pas pu être terminée.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (erreur) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la clôture : $erreur'),
        ),
      );
    }
  }

  // Demander confirmation avant de supprimer une liste
  Future<void> confirmerSuppression(ListeCourses liste) async {
    bool? confirmation = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Supprimer la liste'),
          content: Text(
            'Voulez-vous vraiment supprimer "${liste.nomListe}" ?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    // Ne rien faire si l'utilisateur annule
    if (!mounted || confirmation != true) {
      return;
    }

    await supprimerListe(liste.idListe!);
  }

  // Supprimer une liste de courses
  Future<void> supprimerListe(int idListe) async {
    try {
      int resultat = await gestionnaire.supprimerListe(idListe);

      if (!mounted) return;

      await actualiserListes();

      if (!mounted) return;

      String message = resultat > 0
          ? 'Liste supprimée avec succès.'
          : 'La liste n’a pas pu être supprimée.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (erreur) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la suppression : $erreur'),
        ),
      );
    }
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

                    // Nom de la liste
                    title: Text(liste.nomListe),

                    // Date de création
                    subtitle: Text('Créée le ${liste.dateCreation}'),

                    // Afficher le statut et les actions disponibles
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(liste.statutListe),

                        // Menu disponible uniquement pour les listes en cours
                        if (liste.statutListe == 'en_cours')
                          PopupMenuButton<String>(
                            onSelected: (String choix) {
                              if (choix == 'modifier') {
                                afficherModification(liste);
                              } else if (choix == 'terminer') {
                                confirmerTerminerListe(liste);
                              } else if (choix == 'supprimer') {
                                confirmerSuppression(liste);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'modifier',
                                child: Text('Modifier'),
                              ),
                              PopupMenuItem(
                                value: 'terminer',
                                child: Text('Terminer la liste'),
                              ),
                              PopupMenuItem(
                                value: 'supprimer',
                                child: Text('Supprimer'),
                              ),
                            ],
                          ),
                      ],
                    ),

                    // Ouvrir le contenu de la liste au clic
                    onTap: () {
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
