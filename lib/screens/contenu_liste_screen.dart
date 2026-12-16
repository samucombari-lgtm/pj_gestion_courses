
import 'package:material_ui/material_ui.dart';

import '../models/produit.dart';
import '../database/database_helper.dart';

// Écran de gestion du contenu d'une liste de courses
class ContenuListeScreen extends StatefulWidget {
  // Identifiant de la liste sélectionnée
  final int idListe;

  // Nom de la liste sélectionnée
  final String nomListe;

  const ContenuListeScreen({
    super.key,
    required this.idListe,
    required this.nomListe,
  });

  @override
  State<ContenuListeScreen> createState() =>
      _ContenuListeScreenState();
}

class _ContenuListeScreenState extends State<ContenuListeScreen> {

  // Gestionnaire de la base de données
  final DatabaseHelper gestionnaire = DatabaseHelper();

  // Produits enregistrés dans le catalogue
  List<Produit> produitsDisponibles = [];

  // Produits associés à la liste ouverte
  List<Map<String, Object?>> produitsDeListe = [];

  // Identifiants des produits dont la quantité est en cours de modification
  Set<int> produitsEnModification = {};

  // Indique si les données sont en cours de chargement
  bool chargement = true;

  // Chargement des données à l'ouverture de l'écran
  @override
  void initState() {
    super.initState();
    actualiserDonnees();
  }

  // Récupérer les produits depuis SQLite
  Future<void> actualiserDonnees() async {
    try {
      // Récupérer tous les produits du catalogue
      List<Produit> catalogue =
          await gestionnaire.listerProduits();

      // Récupérer les produits de la liste actuelle
      List<Map<String, Object?>> contenu =
          await gestionnaire.listerProduitsDeListe(widget.idListe);

      // Vérifier que l'écran existe toujours
      if (!mounted) return;

      // Mettre à jour les données affichées
      setState(() {
        produitsDisponibles = catalogue;
        produitsDeListe = contenu;
        chargement = false;
      });

    } catch (erreur) {
      if (!mounted) return;

      setState(() {
        chargement = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de charger les données.'),
        ),
      );
    }
  }

  // Ouvrir la fenêtre d'ajout d'un produit
  Future<void> ouvrirFenetreAjout() async {

    // Récupérer les identifiants des produits déjà présents
    Set<int> identifiantsDejaPresents = produitsDeListe
        .map((ligne) => ligne['id_produit'] as int)
        .toSet();

    // Exclure les produits déjà associés à cette liste
    List<Produit> produitsAChoisir = produitsDisponibles
        .where((produit) =>
            !identifiantsDejaPresents.contains(produit.idProduit))
        .toList();

    // Vérifier qu'il reste des produits disponibles
    if (produitsAChoisir.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Aucun nouveau produit disponible à ajouter.',
          ),
        ),
      );
      return;
    }

    // Premier produit sélectionné par défaut
    Produit? produitSelectionne = produitsAChoisir.first;

    // Quantité initiale
    int quantite = 1;

    // Afficher la fenêtre de sélection
    List<int>? resultat = await showDialog<List<int>>(
      context: context,
      builder: (dialogContext) {

        return StatefulBuilder(
          builder: (contextDialogue, actualiserDialogue) {

            return AlertDialog(
              title: const Text('Ajouter un produit'),

              // Permet de faire défiler le contenu si nécessaire
              scrollable: true,

              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // Liste déroulante des produits disponibles
                  DropdownButtonFormField<Produit>(
                    initialValue: produitSelectionne,
                    decoration: const InputDecoration(
                      labelText: 'Produit',
                      border: OutlineInputBorder(),
                    ),
                    items: produitsAChoisir.map((produit) {
                      return DropdownMenuItem<Produit>(
                        value: produit,
                        child: Text(produit.nomProduit),
                      );
                    }).toList(),

                    onChanged: (nouveauProduit) {
                      actualiserDialogue(() {
                        produitSelectionne = nouveauProduit;
                      });
                    },
                  ),

                  const SizedBox(height: 15),

                  // Champ de saisie de la quantité
                  TextFormField(
                    initialValue: '1',
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Quantité',
                      border: OutlineInputBorder(),
                    ),

                    // Mettre à jour la quantité saisie
                    onChanged: (valeur) {
                      actualiserDialogue(() {
                        quantite = int.tryParse(valeur) ?? 0;
                      });
                    },
                  ),
                ],
              ),

              actions: [

                // Bouton pour annuler
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Annuler'),
                ),

                // Bouton pour confirmer l'ajout
                ElevatedButton(
                  onPressed: () {

                    // Vérifier les informations saisies
                    if (produitSelectionne == null ||
                        produitSelectionne!.idProduit == null ||
                        quantite <= 0) {
                      return;
                    }

                    // Retourner l'identifiant et la quantité
                    Navigator.of(dialogContext).pop([
                      produitSelectionne!.idProduit!,
                      quantite,
                    ]);
                  },
                  child: const Text('Ajouter'),
                ),
              ],
            );
          },
        );
      },
    );

    // Si l'utilisateur a annulé, arrêter la méthode
    if (resultat == null) return;

    // Enregistrer le produit dans la base de données
    await enregistrerProduit(
      resultat[0],
      resultat[1],
    );
  }

  // Enregistrer un produit dans la liste sélectionnée
  Future<void> enregistrerProduit(
    int idProduit,
    int quantite,
  ) async {
    try {
      // Insérer l'association dans la table CONTIENT
      await gestionnaire.ajouterProduitDansListe(
        idProduit,
        widget.idListe,
        quantite: quantite,
      );

      if (!mounted) return;

      // Actualiser l'écran après l'insertion
      await actualiserDonnees();

      if (!mounted) return;

      // Informer l'utilisateur du résultat
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produit ajouté à la liste.'),
        ),
      );

    } catch (erreur) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Une erreur est survenue pendant l\'ajout.',
          ),
        ),
      );
    }
  }

  // Modifier la quantité d'un produit
  Future<void> modifierQuantite(
    int idProduit,
    int quantiteActuelle,
    int variation,
  ) async {

    // Calculer la nouvelle quantité
    int nouvelleQuantite = quantiteActuelle + variation;

    // Empêcher une quantité inférieure à 1
    if (nouvelleQuantite < 1) {
      return;
    }

    // Empêcher plusieurs modifications simultanées du même produit
    if (produitsEnModification.contains(idProduit)) {
      return;
    }

    setState(() {
      produitsEnModification.add(idProduit);
    });

    try {
      // Enregistrer la nouvelle quantité dans SQLite
      int nombreModifications =
          await gestionnaire.modifierQuantiteProduitDansListe(
        idProduit,
        widget.idListe,
        nouvelleQuantite,
      );

      if (!mounted) return;

      // Vérifier que la ligne a bien été modifiée
      if (nombreModifications == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible de modifier la quantité.'),
          ),
        );
        return;
      }

      // Actualiser l'affichage
      await actualiserDonnees();

    } catch (erreur) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors de la modification de la quantité.'),
        ),
      );

    } finally {
      // Autoriser une nouvelle modification
      if (mounted) {
        setState(() {
          produitsEnModification.remove(idProduit);
        });
      }
    }
  }

  // Construire l'interface graphique
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // Barre supérieure
      appBar: AppBar(
        title: Text(widget.nomListe),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),

      // Corps de l'écran
      body: chargement

          // Afficher un indicateur pendant le chargement
          ? const Center(
              child: CircularProgressIndicator(),
            )

          // Afficher un message si la liste est vide
          : produitsDeListe.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shopping_basket,
                        size: 70,
                        color: Colors.green,
                      ),
                      SizedBox(height: 15),
                      Text(
                        'Aucun produit dans cette liste',
                        style: TextStyle(fontSize: 18),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Appuyez sur + pour ajouter un produit.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )

              // Afficher les produits associés à la liste
              : ListView.builder(
                  itemCount: produitsDeListe.length,

                  itemBuilder: (context, index) {

                    // Récupérer les informations du produit
                    Map<String, Object?> ligne =
                        produitsDeListe[index];

                    int idProduit =
                        ligne['id_produit'] as int;

                    String nom =
                        ligne['nom_produit'] as String;

                    String unite =
                        ligne['unite_mesure'] as String;

                    int quantite =
                        ligne['quantite_prevue'] as int;

                    // Vérifier si une modification est en cours
                    bool modificationEnCours =
                        produitsEnModification.contains(idProduit);

                    // Construire une ligne d'affichage
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.shopping_cart_outlined,
                          color: Colors.green,
                        ),

                        title: Text(nom),

                        subtitle: Text('Unité : $unite'),

                        // Boutons de modification de la quantité
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            // Bouton pour diminuer la quantité
                            IconButton(
                              onPressed: modificationEnCours ||
                                      quantite <= 1
                                  ? null
                                  : () {
                                      modifierQuantite(
                                        idProduit,
                                        quantite,
                                        -1,
                                      );
                                    },
                              icon: const Icon(Icons.remove),
                            ),

                            // Afficher la quantité actuelle
                            Text(
                              '$quantite',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            // Bouton pour augmenter la quantité
                            IconButton(
                              onPressed: modificationEnCours
                                  ? null
                                  : () {
                                      modifierQuantite(
                                        idProduit,
                                        quantite,
                                        1,
                                      );
                                    },
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

      // Bouton d'ajout d'un produit
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,

        // Désactiver le bouton pendant le chargement
        onPressed: chargement ? null : ouvrirFenetreAjout,

        child: const Icon(Icons.add),
      ),
    );
  }
}
