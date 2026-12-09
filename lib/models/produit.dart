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
}