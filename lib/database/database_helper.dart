import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/services.dart';

class DatabaseHelper {
  // Ouvrir ou créer la base de données SQLite
  Future<Database> ouvrirBase() async {
    // 1. Récupérer le dossier de stockage SQLite
    String dossier = await getDatabasesPath();

    // 2. Construire le chemin de notre base de données
    String chemin = join(dossier, 'gestion_courses.db');

    // 3. Ouvrir ou créer la base de données
    Database database = await openDatabase(
      chemin,
      version: 1,

      // Activer les clés étrangères
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      // Exécuter le script SQL lors de la première création
      onCreate: (db, version) async {
        await executerScript(db);
      },
    );

    // 4. Retourner la connexion à la base
    return database;
  }

  // Lire et exécuter le fichier SQL
  Future<void> executerScript(Database db) async {
    // Lire le fichier SQL intégré à l'application
    String scriptSQL = await rootBundle.loadString('sql/init.sql');

    // Découper le fichier en lignes
    List<String> lignes = scriptSQL.split('\n');

    // Stocker progressivement une instruction SQL
    StringBuffer instruction = StringBuffer();

    // Indiquer si nous sommes en train de lire un trigger
    bool dansTrigger = false;

    // Parcourir chaque ligne
    for (String ligne in lignes) {
      ligne = ligne.trim();

      // Ignorer les lignes vides et les commentaires
      if (ligne.isEmpty || ligne.startsWith('--')) {
        continue;
      }

      // Détecter le début d'un trigger
      if (ligne.toUpperCase().startsWith('CREATE TRIGGER')) {
        dansTrigger = true;
      }

      // Ajouter la ligne à l'instruction en cours
      instruction.writeln(ligne);

      // Si nous sommes dans un trigger
      if (dansTrigger) {
        // Attendre la fin complète du trigger
        if (ligne.toUpperCase() == 'END;') {
          await db.execute(instruction.toString());

          instruction.clear();
          dansTrigger = false;
        }
      } else {
        // Pour les autres instructions, attendre le point-virgule final
        if (ligne.endsWith(';')) {
          await db.execute(instruction.toString());

          instruction.clear();
        }
      }
    }
  }

  // Ajouter une nouvelle famille dans la base de données
  Future<int> ajouterFamille(String nomFamille) async {
    // Ouvrir la connexion à la base de données
    Database db = await ouvrirBase();

    // Insérer la famille dans la table FAMILLE
    int id = await db.insert('FAMILLE', {'nom_famille': nomFamille});
    // Fermer la connexion après l'insertion.
    await db.close();

    // Retourner l'identifiant de la famille créée
    return id;
  }

  Future<List<Map<String, Object?>>> listerFamilles() async {
    Database db = await ouvrirBase();

    List<Map<String, Object?>> familles = await db.query('FAMILLE');

    await db.close();

    return familles;
  }
}
