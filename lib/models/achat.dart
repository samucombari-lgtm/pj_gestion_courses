class Achat {
  int? idAchat;
  DateTime? dateAchat;
  String? commentaire;
  String statutAchat;
  DateTime? dateAnnulation;
  int idMagasin;
  int idListe;

  Achat({
    this.idAchat,
    this.dateAchat,
    this.commentaire,
    this.statutAchat = 'valide',
    this.dateAnnulation,
    required this.idMagasin,
    required this.idListe,
  });
}