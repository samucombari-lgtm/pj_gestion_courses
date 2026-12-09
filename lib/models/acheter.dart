class Acheter {
  int idAchat;
  int idProduit;
  int quantiteAchetee;
  double? prixUnitairePaye;
  String? commentaire;
  String etatPrecedent;

  Acheter({
    required this.idAchat,
    required this.idProduit,
    required this.quantiteAchetee,
    this.prixUnitairePaye,
    this.commentaire,
    required this.etatPrecedent,
  });
}