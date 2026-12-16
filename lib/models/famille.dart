class Famille {
  int? idFamille;
  String nomFamille;

  Famille({this.idFamille, required this.nomFamille});
  factory Famille.fromMap(Map<String, Object?> map) {
    return Famille(
      idFamille: map['id_famille'] as int?,
      nomFamille: map['nom_famille'] as String,
    );
  }
}
