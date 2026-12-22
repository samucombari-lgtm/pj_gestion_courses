import 'package:material_ui/material_ui.dart';

import '../models/famille.dart';
import '../models/produit.dart';
import '../database/database_helper.dart';

class ProduitsScreen extends StatefulWidget {
  const ProduitsScreen({super.key});

  @override
  State<ProduitsScreen> createState() => _ProduitsScreenState();
}

class _ProduitsScreenState extends State<ProduitsScreen> {
  final TextEditingController controleurNom = TextEditingController();
  final TextEditingController controleurUnite = TextEditingController();

  List<Produit> produits = [];
  List<Famille> familles = [];

  bool chargement = true;

  @override
  void initState() {
    super.initState();
    actualiserDonnees();
  }

  @override
  void dispose() {
    controleurNom.dispose();
    controleurUnite.dispose();
    super.dispose();
  }

  // Charger les produits et les familles depuis SQLite.
  Future<void> actualiserDonnees() async {
    DatabaseHelper gestionnaire = DatabaseHelper();

    try {
      List<Produit> resultatProduits =
          await gestionnaire.listerProduits();

      List<Famille> resultatFamilles =
          await gestionnaire.listerFamilles();

      if (!mounted) return;

      setState(() {
        produits = resultatProduits;
        familles = resultatFamilles;
        chargement = false;
      });
    } catch (erreur) {
      if (!mounted) return;

      setState(() {
        chargement = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de charger les données'),
        ),
      );
    }
  }

  // Retrouver le nom d'une famille grâce à son identifiant.
  String nomFamilleProduit(int idFamille) {
    for (Famille famille in familles) {
      if (famille.idFamille == idFamille) {
        return famille.nomFamille;
      }
    }

    return 'Famille inconnue';
  }

  // Afficher le formulaire d'ajout.
  void afficherFormulaire() {
    if (familles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Crée d’abord une famille de produits'),
        ),
      );
      return;
    }

    controleurNom.clear();
    controleurUnite.text = 'unité';

    int? familleSelectionnee = familles.first.idFamille;

    showDialog(
      context: context,
      builder: (contexteDialogue) {
        return StatefulBuilder(
          builder: (context, setStateDialogue) {
            return AlertDialog(
              title: const Text('Nouveau produit'),

              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controleurNom,
                    decoration: const InputDecoration(
                      labelText: 'Nom du produit',
                      hintText: 'Exemple : Jus d’orange',
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: controleurUnite,
                    decoration: const InputDecoration(
                      labelText: 'Unité de mesure',
                      hintText: 'Exemple : bouteille',
                    ),
                  ),

                  const SizedBox(height: 15),

                  DropdownButtonFormField<int>(
                    initialValue: familleSelectionnee,
                    decoration: const InputDecoration(
                      labelText: 'Famille',
                    ),
                    items: familles.map((famille) {
                      return DropdownMenuItem<int>(
                        value: famille.idFamille!,
                        child: Text(famille.nomFamille),
                      );
                    }).toList(),
                    onChanged: (valeur) {
                      setStateDialogue(() {
                        familleSelectionnee = valeur;
                      });
                    },
                  ),
                ],
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(contexteDialogue);
                  },
                  child: const Text('Annuler'),
                ),

                ElevatedButton(
                  onPressed: () async {
                    String nom = controleurNom.text.trim();
                    String unite = controleurUnite.text.trim();

                    if (nom.isEmpty ||
                        unite.isEmpty ||
                        familleSelectionnee == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Remplis tous les champs'),
                        ),
                      );
                      return;
                    }

                    try {
                      DatabaseHelper gestionnaire = DatabaseHelper();

                      Produit nouveauProduit = Produit(
                        nomProduit: nom,
                        uniteMesure: unite,
                        idFamille: familleSelectionnee!,
                      );

                      await gestionnaire.ajouterProduit(nouveauProduit);

                      if (!mounted) return;

                      // Fermer le dialogue uniquement s'il est encore ouvert.
                      if (contexteDialogue.mounted) {
                        Navigator.pop(contexteDialogue);
                      }

                      await actualiserDonnees();

                      if (!mounted) return;

                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('Produit enregistré'),
                        ),
                      );
                    } catch (erreur) {
                      if (!mounted) return;

                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('Erreur lors de l’enregistrement'),
                        ),
                      );
                    }
                  },
                  child: const Text('Enregistrer'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes produits'),
        backgroundColor: Colors.green,
      ),

      body: chargement
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : produits.isEmpty
              ? const Center(
                  child: Text('Aucun produit enregistré'),
                )
              : ListView.builder(
                  itemCount: produits.length,
                  itemBuilder: (context, index) {
                    Produit produit = produits[index];

                    return ListTile(
                      leading: const Icon(Icons.shopping_basket),
                      title: Text(produit.nomProduit),
                      subtitle: Text(
                        '${produit.uniteMesure} - '
                        '${nomFamilleProduit(produit.idFamille)}',
                      ),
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
