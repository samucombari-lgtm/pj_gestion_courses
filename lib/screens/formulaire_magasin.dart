
import 'package:material_ui/material_ui.dart';

import '../models/magasin.dart';

// Formulaire indépendant pour ajouter ou modifier un magasin
class FormulaireMagasin extends StatefulWidget {
  final Magasin? magasin;

  const FormulaireMagasin({
    super.key,
    this.magasin,
  });

  @override
  State<FormulaireMagasin> createState() =>
      _FormulaireMagasinState();
}

class _FormulaireMagasinState extends State<FormulaireMagasin> {
  // Contrôleurs des champs de saisie
  late final TextEditingController controleurNom;
  late final TextEditingController controleurAdresse;
  late final TextEditingController controleurVille;

  // Message affiché si un champ obligatoire est vide
  String? erreurValidation;

  @override
  void initState() {
    super.initState();

    // Préremplir les champs si nous modifions un magasin
    controleurNom = TextEditingController(
      text: widget.magasin?.nomMagasin ?? '',
    );

    controleurAdresse = TextEditingController(
      text: widget.magasin?.adresse ?? '',
    );

    controleurVille = TextEditingController(
      text: widget.magasin?.ville ?? '',
    );
  }

  @override
  void dispose() {
    // Libérer les contrôleurs lorsque le formulaire est détruit
    controleurNom.dispose();
    controleurAdresse.dispose();
    controleurVille.dispose();

    super.dispose();
  }

  // Vérifier les champs et renvoyer le magasin à l'écran principal
  void enregistrer() {
    String nom = controleurNom.text.trim();
    String adresse = controleurAdresse.text.trim();
    String ville = controleurVille.text.trim();

    if (nom.isEmpty || adresse.isEmpty || ville.isEmpty) {
      setState(() {
        erreurValidation = 'Remplis tous les champs.';
      });
      return;
    }

    // Créer l'objet contenant les informations du magasin
    Magasin nouveauMagasin = Magasin(
      idMagasin: widget.magasin?.idMagasin,
      nomMagasin: nom,
      adresse: adresse,
      ville: ville,
    );

    // Retourner le magasin à l'écran qui a ouvert le formulaire
    Navigator.of(context).pop(nouveauMagasin);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.magasin == null
            ? 'Nouveau magasin'
            : 'Modifier le magasin',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controleurNom,
              maxLength: 50,
              decoration: const InputDecoration(
                labelText: 'Nom du magasin',
                hintText: 'Exemple : Carrefour',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controleurAdresse,
              maxLength: 150,
              decoration: const InputDecoration(
                labelText: 'Adresse',
                hintText: 'Exemple : 10 rue de la Gare',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controleurVille,
              maxLength: 50,
              decoration: const InputDecoration(
                labelText: 'Ville',
                hintText: 'Exemple : Bressuire',
              ),
            ),

            // Afficher une erreur si les champs sont incomplets
            if (erreurValidation != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  erreurValidation!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: enregistrer,
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}
