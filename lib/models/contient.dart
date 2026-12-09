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
}