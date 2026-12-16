class Produit {
  int? idProduit;
  String nomProduit;
  String? description;
  String uniteMesure;
  String? photoProduit;
  double? prixHabituel;
  int idFamille;

  Produit({
    this.idProduit,
    required this.nomProduit,
    this.description,
    required this.uniteMesure,
    this.photoProduit,
    this.prixHabituel,
    required this.idFamille,
  });

  // Transformer une ligne SQLite en objet Produit
  factory Produit.fromMap(Map<String, Object?> map) {
    return Produit(
      idProduit: map['id_produit'] as int?,
      nomProduit: map['nom_produit'] as String,
      description: map['description'] as String?,
      uniteMesure: map['unite_mesure'] as String,
      photoProduit: map['photo_produit'] as String?,
      prixHabituel: (map['prix_habituel'] as num?)?.toDouble(),
      idFamille: map['id_famille'] as int,
    );
  }

  // Transformer un objet Produit en données SQLite
  Map<String, Object?> toMap() {
    return {
      'id_produit': idProduit,
      'nom_produit': nomProduit,
      'description': description,
      'unite_mesure': uniteMesure,
      'photo_produit': photoProduit,
      'prix_habituel': prixHabituel,
      'id_famille': idFamille,
    };
  }
}
