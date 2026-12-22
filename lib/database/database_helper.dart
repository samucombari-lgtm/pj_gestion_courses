
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/famille.dart';
import '../models/liste_courses.dart';
import '../models/magasin.dart';
import '../models/produit.dart';

class DatabaseHelper {
  // Ouvrir ou créer la base de données SQLite
  Future<Database> ouvrirBase() async {
    // 1. Récupérer le dossier de stockage de SQLite
    String dossier = await getDatabasesPath();

    // 2. Construire le chemin de notre base de données
    String chemin = join(dossier, 'gestion_courses.db');

    // 3. Ouvrir ou créer la base de données
    Database database = await openDatabase(
      chemin,
      version: 2,

      // Activer les clés étrangères
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      // Exécuter le script SQL lors de la première création
      onCreate: (db, version) async {
        await executerScript(db);
      },

      // Mettre à jour la base lorsqu'une nouvelle version est installée
      onUpgrade: (db, ancienneVersion, nouvelleVersion) async {
        if (ancienneVersion < 2) {
          await executerScript(db);
        }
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

  // ============================================================
  // GESTION DES FAMILLES
  // ============================================================

  // Ajouter une nouvelle famille dans la base de données
  Future<int> ajouterFamille(String nomFamille) async {
    Database db = await ouvrirBase();

    int id = await db.insert('FAMILLE', {
      'nom_famille': nomFamille,
    });

    await db.close();

    return id;
  }

  // Récupérer toutes les familles depuis la base de données
  Future<List<Famille>> listerFamilles() async {
    Database db = await ouvrirBase();

    List<Map<String, Object?>> familles = await db.query('FAMILLE');

    List<Famille> resultat = [];

    for (var ligne in familles) {
      resultat.add(Famille.fromMap(ligne));
    }

    await db.close();

    return resultat;
  }

  // ============================================================
  // GESTION DES MAGASINS
  // ============================================================

  // Ajouter un nouveau magasin
  Future<int> ajouterMagasin(Magasin magasin) async {
    Database db = await ouvrirBase();

    try {
      // Enregistrer les informations du magasin
      int id = await db.insert('MAGASIN', {
        'nom_magasin': magasin.nomMagasin,
        'adresse': magasin.adresse,
        'ville': magasin.ville,
      });

      return id;
    } finally {
      // Fermer la connexion même en cas d'erreur
      await db.close();
    }
  }

  // Récupérer tous les magasins
  Future<List<Magasin>> listerMagasins() async {
    Database db = await ouvrirBase();

    try {
      // Récupérer les magasins classés par nom
      List<Map<String, Object?>> lignes = await db.query(
        'MAGASIN',
        orderBy: 'nom_magasin ASC',
      );

      List<Magasin> resultat = [];

      // Transformer les lignes SQL en objets Magasin
      for (var ligne in lignes) {
        resultat.add(
          Magasin(
            idMagasin: ligne['id_magasin'] as int,
            nomMagasin: ligne['nom_magasin'] as String,
            adresse: ligne['adresse'] as String,
            ville: ligne['ville'] as String,
          ),
        );
      }

      return resultat;
    } finally {
      await db.close();
    }
  }

  // Modifier les informations d'un magasin
  Future<int> modifierMagasin(Magasin magasin) async {
    Database db = await ouvrirBase();

    try {
      int nombreModifications = await db.update(
        'MAGASIN',
        {
          'nom_magasin': magasin.nomMagasin,
          'adresse': magasin.adresse,
          'ville': magasin.ville,
        },
        where: 'id_magasin = ?',
        whereArgs: [magasin.idMagasin],
      );

      return nombreModifications;
    } finally {
      await db.close();
    }
  }

  // Supprimer un magasin
  Future<int> supprimerMagasin(int idMagasin) async {
    Database db = await ouvrirBase();

    try {
      int nombreSuppressions = await db.delete(
        'MAGASIN',
        where: 'id_magasin = ?',
        whereArgs: [idMagasin],
      );

      return nombreSuppressions;
    } finally {
      await db.close();
    }
  }

  // ============================================================
  // GESTION DES LISTES DE COURSES
  // ============================================================

  // Ajouter une liste de courses
  Future<int> ajouterListe(String nomListe) async {
    Database db = await ouvrirBase();

    int id = await db.insert('LISTE_COURSES', {
      'nom_liste': nomListe,
    });

    await db.close();

    return id;
  }

  // Récupérer toutes les listes de courses
  Future<List<ListeCourses>> listerListes() async {
    Database db = await ouvrirBase();

    List<Map<String, Object?>> lignes = await db.query('LISTE_COURSES');

    List<ListeCourses> resultat = [];

    for (var ligne in lignes) {
      resultat.add(ListeCourses.fromMap(ligne));
    }

    await db.close();

    return resultat;
  }
    // Récupérer uniquement les listes terminées
  Future<List<ListeCourses>> listerListesTerminees() async {
    Database db = await ouvrirBase();

    List<Map<String, Object?>> lignes = await db.query(
      'LISTE_COURSES',
      where: 'statut_liste = ?',
      whereArgs: ['terminee'],
    );

    List<ListeCourses> resultat = [];

    for (var ligne in lignes) {
      resultat.add(ListeCourses.fromMap(ligne));
    }

    await db.close();

    return resultat;
  }

  // Modifier le nom d'une liste de courses
  Future<int> modifierListe(
    int idListe,
    String nouveauNom,
  ) async {
    Database db = await ouvrirBase();

    int nombreModifications = await db.update(
      'LISTE_COURSES',
      {
        'nom_liste': nouveauNom,
      },
      where: "id_liste = ? AND statut_liste = 'en_cours'",
      whereArgs: [idListe],
    );

    await db.close();

    return nombreModifications;
  }

  // Terminer une liste de courses
  Future<int> terminerListe(int idListe) async {
    Database db = await ouvrirBase();

    int nombreModifications = await db.update(
      'LISTE_COURSES',
      {
        'statut_liste': 'terminee',
      },
      where: "id_liste = ? AND statut_liste = 'en_cours'",
      whereArgs: [idListe],
    );

    await db.close();

    return nombreModifications;
  }

  // Supprimer une liste de courses
  Future<int> supprimerListe(int idListe) async {
    Database db = await ouvrirBase();

    try {
      // Regrouper les suppressions dans une transaction
      int nombreSuppressions = await db.transaction((txn) async {
        // Vérifier que la liste existe et qu'elle est encore en cours
        List<Map<String, Object?>> listes = await txn.query(
          'LISTE_COURSES',
          columns: ['id_liste'],
          where: "id_liste = ? AND statut_liste = 'en_cours'",
          whereArgs: [idListe],
        );

        if (listes.isEmpty) {
          return 0;
        }

        // Supprimer les associations entre les produits et la liste
        await txn.delete(
          'CONTIENT',
          where: 'id_liste = ?',
          whereArgs: [idListe],
        );

        // Supprimer la liste elle-même
        int resultat = await txn.delete(
          'LISTE_COURSES',
          where: "id_liste = ? AND statut_liste = 'en_cours'",
          whereArgs: [idListe],
        );

        return resultat;
      });

      return nombreSuppressions;
    } finally {
      await db.close();
    }
  }

  // ============================================================
  // GESTION DES PRODUITS
  // ============================================================

  // Ajouter un produit dans le catalogue
  Future<int> ajouterProduit(Produit produit) async {
    Database db = await ouvrirBase();

    Map<String, Object?> donnees = produit.toMap();

    // L'identifiant est généré automatiquement par SQLite
    donnees.remove('id_produit');

    int id = await db.insert('PRODUIT', donnees);

    await db.close();

    return id;
  }

  // Ajouter un produit avec ses magasins associés
  Future<int> ajouterProduitAvecMagasins(
    Produit produit,
    List<int> identifiantsMagasins,
  ) async {
    Database db = await ouvrirBase();

    try {
      // Regrouper les opérations dans une transaction
      int idProduit = await db.transaction((transaction) async {
        // Préparer les informations du produit
        Map<String, Object?> donnees = produit.toMap();

        // L'identifiant sera généré par SQLite
        donnees.remove('id_produit');

        // Enregistrer le produit et récupérer son identifiant
        int nouvelIdProduit = await transaction.insert(
          'PRODUIT',
          donnees,
        );

        // Enregistrer chaque association avec un magasin
        for (int idMagasin in identifiantsMagasins) {
          await transaction.insert('ETRE_DISPONIBLE', {
            'id_produit': nouvelIdProduit,
            'id_magasin': idMagasin,
          });
        }

        return nouvelIdProduit;
      });

      return idProduit;
    } finally {
      // Fermer la connexion à la base de données
      await db.close();
    }
  }

  // Récupérer les identifiants des magasins associés à un produit
  Future<List<int>> listerMagasinsProduit(int idProduit) async {
    Database db = await ouvrirBase();

    try {
      List<Map<String, Object?>> lignes = await db.query(
        'ETRE_DISPONIBLE',
        columns: ['id_magasin'],
        where: 'id_produit = ?',
        whereArgs: [idProduit],
      );

      List<int> identifiants = [];

      for (var ligne in lignes) {
        identifiants.add(ligne['id_magasin'] as int);
      }

      return identifiants;
    } finally {
      await db.close();
    }
  }

  // Modifier un produit et ses magasins associés
  Future<int> modifierProduitAvecMagasins(
    Produit produit,
    List<int> identifiantsMagasins,
  ) async {
    if (produit.idProduit == null) {
      throw ArgumentError('Identifiant du produit manquant.');
    }

    Database db = await ouvrirBase();

    try {
      int resultat = await db.transaction((transaction) async {
        // Modifier les informations du produit
        Map<String, Object?> donnees = produit.toMap();
        donnees.remove('id_produit');

        int nombreModifications = await transaction.update(
          'PRODUIT',
          donnees,
          where: 'id_produit = ?',
          whereArgs: [produit.idProduit],
        );

        // Si le produit n'existe pas, arrêter la transaction
        if (nombreModifications == 0) {
          return 0;
        }

        // Supprimer les anciennes associations
        await transaction.delete(
          'ETRE_DISPONIBLE',
          where: 'id_produit = ?',
          whereArgs: [produit.idProduit],
        );

        // Enregistrer les nouvelles associations
        for (int idMagasin in identifiantsMagasins) {
          await transaction.insert('ETRE_DISPONIBLE', {
            'id_produit': produit.idProduit,
            'id_magasin': idMagasin,
          });
        }

        return nombreModifications;
      });

      return resultat;
    } finally {
      await db.close();
    }
  }

  // Récupérer tous les produits du catalogue
  Future<List<Produit>> listerProduits() async {
    Database db = await ouvrirBase();

    List<Map<String, Object?>> lignes = await db.query(
      'PRODUIT',
      orderBy: 'nom_produit ASC',
    );

    List<Produit> resultat = [];

    for (var ligne in lignes) {
      resultat.add(Produit.fromMap(ligne));
    }

    await db.close();

    return resultat;
  }

  // ============================================================
  // GESTION DU CONTENU DES LISTES
  // ============================================================

  // Vérifier si une liste existe et si elle est encore en cours
  Future<bool> verifierListeEnCours(Database db, int idListe) async {
    List<Map<String, Object?>> resultat = await db.query(
      'LISTE_COURSES',
      columns: ['id_liste'],
      where: "id_liste = ? AND statut_liste = 'en_cours'",
      whereArgs: [idListe],
    );

    return resultat.isNotEmpty;
  }

  // Ajouter un produit dans une liste de courses
  Future<int> ajouterProduitDansListe(
    int idProduit,
    int idListe, {
    int quantite = 1,
  }) async {
    Database db = await ouvrirBase();

    try {
      bool autorisation = await verifierListeEnCours(db, idListe);

      if (!autorisation) {
        return 0;
      }

      int id = await db.insert('CONTIENT', {
        'id_produit': idProduit,
        'id_liste': idListe,
        'quantite_prevue': quantite,
      });

      return id;
    } finally {
      await db.close();
    }
  }

  // Modifier la quantité prévue d'un produit dans une liste
  Future<int> modifierQuantiteProduitDansListe(
    int idProduit,
    int idListe,
    int nouvelleQuantite,
  ) async {
    if (nouvelleQuantite < 1) {
      throw ArgumentError(
        'La quantité doit être supérieure à zéro.',
      );
    }

    Database db = await ouvrirBase();

    try {
      bool autorisation = await verifierListeEnCours(db, idListe);

      if (!autorisation) {
        return 0;
      }

      int nombreModifications = await db.update(
        'CONTIENT',
        {
          'quantite_prevue': nouvelleQuantite,
        },
        where: 'id_produit = ? AND id_liste = ?',
        whereArgs: [idProduit, idListe],
      );

      return nombreModifications;
    } finally {
      await db.close();
    }
  }

  // Modifier l'état d'un produit dans une liste
  Future<int> modifierEtatProduitDansListe(
    int idProduit,
    int idListe,
    bool estAchete,
  ) async {
    String nouvelEtat = estAchete ? 'achete' : 'a_acheter';

    Database db = await ouvrirBase();

    try {
      bool autorisation = await verifierListeEnCours(db, idListe);

      if (!autorisation) {
        return 0;
      }

      int nombreModifications = await db.update(
        'CONTIENT',
        {
          'etat_produit': nouvelEtat,
        },
        where: 'id_produit = ? AND id_liste = ?',
        whereArgs: [idProduit, idListe],
      );

      return nombreModifications;
    } finally {
      await db.close();
    }
  }

  // Récupérer les produits associés à une liste
  Future<List<Map<String, Object?>>> listerProduitsDeListe(
    int idListe,
  ) async {
    Database db = await ouvrirBase();

    List<Map<String, Object?>> resultat = await db.rawQuery(
      '''
      SELECT
        p.id_produit,
        p.nom_produit,
        p.unite_mesure,
        c.quantite_prevue,
        c.etat_produit
      FROM CONTIENT c
      INNER JOIN PRODUIT p
        ON c.id_produit = p.id_produit
      WHERE c.id_liste = ?
      ORDER BY p.nom_produit ASC
      ''',
      [idListe],
    );

    await db.close();

    return resultat;
  }
}
