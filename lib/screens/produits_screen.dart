
import 'package:material_ui/material_ui.dart';

import '../models/famille.dart';
import '../models/magasin.dart';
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
  List<Magasin> magasins = [];

  // Identifiants des magasins sélectionnés.
  Set<int> magasinsSelectionnes = {};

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

  // Charger les produits, familles et magasins depuis SQLite.
  Future<void> actualiserDonnees() async {
    DatabaseHelper gestionnaire = DatabaseHelper();

    try {
      List<Produit> resultatProduits =
          await gestionnaire.listerProduits();

      List<Famille> resultatFamilles =
          await gestionnaire.listerFamilles();

      List<Magasin> resultatMagasins =
          await gestionnaire.listerMagasins();

      if (!mounted) return;

      setState(() {
        produits = resultatProduits;
        familles = resultatFamilles;
        magasins = resultatMagasins;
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

  // Afficher le formulaire d'ajout ou de modification.
  Future<void> afficherFormulaire({Produit? produit}) async {
    if (familles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Crée d’abord une famille de produits'),
        ),
      );
      return;
    }

    DatabaseHelper gestionnaire = DatabaseHelper();

    // Vérifier si nous sommes en mode modification.
    bool modeModification = produit != null;

    // Préremplir les champs si un produit est sélectionné.
    controleurNom.text = produit?.nomProduit ?? '';
    controleurUnite.text = produit?.uniteMesure ?? 'unité';

    // Récupérer les magasins déjà associés au produit.
    magasinsSelectionnes = {};

    if (modeModification && produit.idProduit != null) {
      try {
        List<int> identifiants =
            await gestionnaire.listerMagasinsProduit(
          produit.idProduit!,
        );

        magasinsSelectionnes = identifiants.toSet();
      } catch (erreur) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible de récupérer les magasins'),
          ),
        );
        return;
      }
    }

    if (!mounted) return;

    // Conserver la famille actuelle ou choisir la première.
    int? familleSelectionnee = familles.any(
      (famille) => famille.idFamille == produit?.idFamille,
    )
        ? produit!.idFamille
        : familles.first.idFamille;

    showDialog(
      context: context,
      builder: (contexteDialogue) {
        return StatefulBuilder(
          builder: (contextDialogue, setStateDialogue) {
            return AlertDialog(
              title: Text(
                modeModification
                    ? 'Modifier le produit'
                    : 'Nouveau produit',
              ),

              content: SingleChildScrollView(
                child: Column(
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

                    const SizedBox(height: 20),

                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Magasins associés (facultatif)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Afficher les magasins disponibles.
                    if (magasins.isEmpty)
                      const Text(
                        'Aucun magasin enregistré',
                      )
                    else
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: magasins.map((magasin) {
                          int? idMagasin = magasin.idMagasin;

                          if (idMagasin == null) {
                            return const SizedBox.shrink();
                          }

                          return CheckboxListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(magasin.nomMagasin),
                            subtitle: Text(magasin.ville),
                            value: magasinsSelectionnes.contains(
                              idMagasin,
                            ),
                            onChanged: (selection) {
                              setStateDialogue(() {
                                if (selection == true) {
                                  magasinsSelectionnes.add(idMagasin);
                                } else {
                                  magasinsSelectionnes.remove(idMagasin);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(contextDialogue);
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
                      ScaffoldMessenger.of(contextDialogue).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Remplis tous les champs obligatoires',
                          ),
                        ),
                      );
                      return;
                    }

                    try {
                      // Construire le produit avec les nouvelles valeurs.
                      Produit produitModifie = Produit(
                        idProduit: produit?.idProduit,
                        nomProduit: nom,
                        uniteMesure: unite,
                        idFamille: familleSelectionnee!,
                        description: produit?.description,
                        photoProduit: produit?.photoProduit,
                        prixHabituel: produit?.prixHabituel,
                      );

                      if (modeModification) {
                        // Modifier le produit et ses magasins.
                        await gestionnaire.modifierProduitAvecMagasins(
                          produitModifie,
                          magasinsSelectionnes.toList(),
                        );
                      } else {
                        // Ajouter le produit et ses magasins.
                        await gestionnaire.ajouterProduitAvecMagasins(
                          produitModifie,
                          magasinsSelectionnes.toList(),
                        );
                      }

                      if (!contextDialogue.mounted) return;

                      Navigator.pop(contextDialogue);

                      // Actualiser le catalogue.
                      await actualiserDonnees();

                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            modeModification
                                ? 'Produit modifié'
                                : 'Produit enregistré',
                          ),
                        ),
                      );
                    } catch (erreur) {
                      if (!contextDialogue.mounted) return;

                      ScaffoldMessenger.of(contextDialogue).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Erreur lors de l’enregistrement',
                          ),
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

                      // Cliquer sur un produit pour le modifier.
                      onTap: () {
                        afficherFormulaire(produit: produit);
                      },

                      trailing: const Icon(Icons.edit),
                    );
                  },
                ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          afficherFormulaire();
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
    );
  }
}
