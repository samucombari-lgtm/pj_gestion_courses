
import 'package:material_ui/material_ui.dart';

import '../models/magasin.dart';
import '../database/database_helper.dart';
import 'formulaire_magasin.dart';

class MagasinsScreen extends StatefulWidget {
  const MagasinsScreen({super.key});

  @override
  State<MagasinsScreen> createState() => _MagasinsScreenState();
}

class _MagasinsScreenState extends State<MagasinsScreen> {
  // Gérer l'accès à la base de données
  final DatabaseHelper gestionnaire = DatabaseHelper();

  // Stocker les magasins récupérés depuis SQLite
  List<Magasin> magasins = [];

  // Indiquer si les données sont en cours de chargement
  bool chargement = true;

  @override
  void initState() {
    super.initState();
    actualiserDonnees();
  }

  // Charger les magasins depuis la base de données
  Future<void> actualiserDonnees() async {
    try {
      List<Magasin> resultat = await gestionnaire.listerMagasins();

      if (!mounted) return;

      setState(() {
        magasins = resultat;
        chargement = false;
      });
    } catch (erreur) {
      if (!mounted) return;

      setState(() {
        chargement = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de charger les magasins'),
        ),
      );
    }
  }

  // Ouvrir le formulaire d'ajout ou de modification
  Future<void> afficherFormulaire({Magasin? magasin}) async {
    // Ouvrir le formulaire et récupérer le magasin saisi
    Magasin? resultat = await showDialog<Magasin>(
      context: context,
      builder: (context) {
        return FormulaireMagasin(magasin: magasin);
      },
    );

    // Si l'utilisateur a annulé, ne rien enregistrer
    if (resultat == null) return;

    try {
      if (magasin == null) {
        // Ajouter un nouveau magasin
        await gestionnaire.ajouterMagasin(resultat);
      } else {
        // Modifier le magasin existant
        await gestionnaire.modifierMagasin(resultat);
      }

      if (!mounted) return;

      // Actualiser la liste après l'enregistrement
      await actualiserDonnees();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            magasin == null
                ? 'Magasin enregistré'
                : 'Magasin modifié',
          ),
        ),
      );
    } catch (erreur) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors de l’enregistrement'),
        ),
      );
    }
  }

  // Demander confirmation avant de supprimer un magasin
  Future<void> confirmerSuppression(Magasin magasin) async {
    bool? confirmation = await showDialog<bool>(
      context: context,
      builder: (contexteDialogue) {
        return AlertDialog(
          title: const Text('Supprimer le magasin'),
          content: Text(
            'Veux-tu vraiment supprimer ${magasin.nomMagasin} ?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(contexteDialogue, false);
              },
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(contexteDialogue, true);
              },
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (confirmation != true) return;

    try {
      await gestionnaire.supprimerMagasin(
        magasin.idMagasin!,
      );

      if (!mounted) return;

      await actualiserDonnees();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Magasin supprimé'),
        ),
      );
    } catch (erreur) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de supprimer le magasin'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes magasins'),
        backgroundColor: Colors.green,
      ),

      body: chargement
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : magasins.isEmpty
              ? const Center(
                  child: Text('Aucun magasin enregistré'),
                )
              : ListView.builder(
                  itemCount: magasins.length,
                  itemBuilder: (context, index) {
                    Magasin magasin = magasins[index];

                    return ListTile(
                      leading: const Icon(Icons.store),
                      title: Text(magasin.nomMagasin),
                      subtitle: Text(
                        '${magasin.adresse}\n${magasin.ville}',
                      ),
                      isThreeLine: true,

                      // Menu de modification et de suppression
                      trailing: PopupMenuButton<String>(
                        onSelected: (valeur) {
                          if (valeur == 'modifier') {
                            afficherFormulaire(
                              magasin: magasin,
                            );
                          } else if (valeur == 'supprimer') {
                            confirmerSuppression(magasin);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'modifier',
                            child: Text('Modifier'),
                          ),
                          const PopupMenuItem(
                            value: 'supprimer',
                            child: Text('Supprimer'),
                          ),
                        ],
                      ),
                    );
                  },
                ),

      // Bouton pour ajouter un magasin
      floatingActionButton: FloatingActionButton(
        onPressed: () => afficherFormulaire(),
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
    );
  }
}
