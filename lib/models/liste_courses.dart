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

  // Transformer les données SQLite en objet Dart
  factory ListeCourses.fromMap(Map<String, Object?> map) {
    return ListeCourses(
      idListe: map['id_liste'] as int?,
      nomListe: map['nom_liste'] as String,
      dateCreation: DateTime.parse(map['date_creation'] as String),
      dateModification: DateTime.parse(map['date_modification'] as String),
      statutListe: map['statut_liste'] as String,
    );
  }

  // Transformer l'objet Dart en données SQLite
  Map<String, Object?> toMap() {
    return {
      'id_liste': idListe,
      'nom_liste': nomListe,
      'date_creation': dateCreation?.toIso8601String(),
      'date_modification': dateModification?.toIso8601String(),
      'statut_liste': statutListe,
    };
  }
}
