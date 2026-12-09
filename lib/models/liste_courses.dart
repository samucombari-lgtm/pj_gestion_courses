class ListeCourses {
  int? idListe;
  String nomListe;
  DateTime? dateCreation;
  DateTime? dateModification;
  String statutListe;

  ListeCourses({
    this.idListe,
    required this.nomListe,
    this.dateCreation,
    this.dateModification,
    this.statutListe = 'en_cours',
  });
}