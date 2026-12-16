class Contient {
  int idProduit;
  int idListe;
  int quantitePrevue;
  String etatProduit;
  String? commentaire;

  Contient({
    required this.idProduit,
    required this.idListe,
    this.quantitePrevue = 1,
    this.etatProduit = 'a_acheter',
    this.commentaire,
  });

  // Transformer une ligne SQLite en objet Contient
  factory Contient.fromMap(Map<String, Object?> map) {
    return Contient(
      idProduit: map['id_produit'] as int,
      idListe: map['id_liste'] as int,
      quantitePrevue: map['quantite_prevue'] as int,
      etatProduit: map['etat_produit'] as String,
      commentaire: map['commentaire'] as String?,
    );
  }

  // Transformer un objet Contient en données SQLite
  Map<String, Object?> toMap() {
    return {
      'id_produit': idProduit,
      'id_liste': idListe,
      'quantite_prevue': quantitePrevue,
      'etat_produit': etatProduit,
      'commentaire': commentaire,
    };
  }
}
