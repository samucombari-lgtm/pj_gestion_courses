-- ============================================================
-- Projet E6 BTS SIO SLAM
-- Application mobile de gestion de listes de courses
-- Base locale : SQLite
-- Fichier : init.sql
--
-- A executer sur une base vide.
-- Les cles etrangeres doivent etre activees sur CHAQUE connexion.
-- ============================================================

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS LISTE_COURSES (
    id_liste INTEGER PRIMARY KEY AUTOINCREMENT,
    nom_liste TEXT NOT NULL
        CHECK (length(nom_liste) BETWEEN 1 AND 100),
    date_creation TEXT NOT NULL DEFAULT (date('now', 'localtime')),
    date_modification TEXT NOT NULL DEFAULT (date('now', 'localtime')),
    statut_liste TEXT NOT NULL DEFAULT 'en_cours'
        CHECK (statut_liste IN ('en_cours', 'terminee', 'archivee'))
);

CREATE TABLE IF NOT EXISTS FAMILLE (
    id_famille INTEGER PRIMARY KEY AUTOINCREMENT,
    nom_famille TEXT NOT NULL UNIQUE
        CHECK (length(nom_famille) BETWEEN 1 AND 50)
);

CREATE TABLE IF NOT EXISTS MAGASIN (
    id_magasin INTEGER PRIMARY KEY AUTOINCREMENT,
    nom_magasin TEXT NOT NULL
        CHECK (length(nom_magasin) BETWEEN 1 AND 50),
    adresse TEXT NOT NULL
        CHECK (length(adresse) BETWEEN 1 AND 150),
    ville TEXT NOT NULL
        CHECK (length(ville) BETWEEN 1 AND 50)
);

CREATE TABLE IF NOT EXISTS PRODUIT (
    id_produit INTEGER PRIMARY KEY AUTOINCREMENT,
    nom_produit TEXT NOT NULL
        CHECK (length(nom_produit) BETWEEN 1 AND 50),
    description TEXT
        CHECK (description IS NULL OR length(description) <= 100),
    unite_mesure TEXT NOT NULL
        CHECK (length(unite_mesure) BETWEEN 1 AND 20),
    photo_produit TEXT
        CHECK (photo_produit IS NULL OR length(photo_produit) <= 255),
    prix_habituel NUMERIC
        CHECK (prix_habituel IS NULL OR prix_habituel >= 0),
    id_famille INTEGER NOT NULL,
    FOREIGN KEY (id_famille)
        REFERENCES FAMILLE(id_famille)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS ACHAT (
    id_achat INTEGER PRIMARY KEY AUTOINCREMENT,
    date_achat TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
    commentaire TEXT
        CHECK (commentaire IS NULL OR length(commentaire) <= 255),
    statut_achat TEXT NOT NULL DEFAULT 'valide'
        CHECK (statut_achat IN ('valide', 'annule')),
    date_annulation TEXT,
    id_magasin INTEGER NOT NULL,
    id_liste INTEGER NOT NULL,
    CHECK (
        (statut_achat = 'valide' AND date_annulation IS NULL)
        OR
        (statut_achat = 'annule' AND date_annulation IS NOT NULL)
    ),
    FOREIGN KEY (id_magasin)
        REFERENCES MAGASIN(id_magasin)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    FOREIGN KEY (id_liste)
        REFERENCES LISTE_COURSES(id_liste)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS ACHETER (
    id_achat INTEGER NOT NULL,
    id_produit INTEGER NOT NULL,
    quantite_achetee INTEGER NOT NULL CHECK (quantite_achetee > 0),
    -- NULL signifie que le prix reel n'a pas ete renseigne.
    prix_unitaire_paye NUMERIC
        CHECK (prix_unitaire_paye IS NULL OR prix_unitaire_paye >= 0),
    commentaire TEXT
        CHECK (commentaire IS NULL OR length(commentaire) <= 255),
    etat_precedent TEXT NOT NULL
        CHECK (etat_precedent IN
            ('a_acheter', 'dans_chariot', 'achete', 'non_achete')),
    PRIMARY KEY (id_achat, id_produit),
    FOREIGN KEY (id_achat)
        REFERENCES ACHAT(id_achat)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    FOREIGN KEY (id_produit)
        REFERENCES PRODUIT(id_produit)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS CONTIENT (
    id_produit INTEGER NOT NULL,
    id_liste INTEGER NOT NULL,
    quantite_prevue INTEGER NOT NULL DEFAULT 1
        CHECK (quantite_prevue > 0),
    etat_produit TEXT NOT NULL DEFAULT 'a_acheter'
        CHECK (etat_produit IN
            ('a_acheter', 'dans_chariot', 'achete', 'non_achete')),
    commentaire TEXT
        CHECK (commentaire IS NULL OR length(commentaire) <= 50),
    PRIMARY KEY (id_produit, id_liste),
    FOREIGN KEY (id_produit)
        REFERENCES PRODUIT(id_produit)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    FOREIGN KEY (id_liste)
        REFERENCES LISTE_COURSES(id_liste)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS ETRE_DISPONIBLE (
    id_produit INTEGER NOT NULL,
    id_magasin INTEGER NOT NULL,
    PRIMARY KEY (id_produit, id_magasin),
    FOREIGN KEY (id_produit)
        REFERENCES PRODUIT(id_produit)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (id_magasin)
        REFERENCES MAGASIN(id_magasin)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Un produit achete doit deja appartenir a la liste concernee.
CREATE TRIGGER IF NOT EXISTS verifier_produit_dans_liste_achat
BEFORE INSERT ON ACHETER
FOR EACH ROW
WHEN NOT EXISTS (
    SELECT 1
    FROM ACHAT a
    JOIN CONTIENT c ON c.id_liste = a.id_liste
    WHERE a.id_achat = NEW.id_achat
      AND c.id_produit = NEW.id_produit
)
BEGIN
    SELECT RAISE(ABORT,
        'Le produit doit appartenir a la liste associee a cet achat');
END;

CREATE TRIGGER IF NOT EXISTS verifier_produit_dans_liste_achat_update
BEFORE UPDATE OF id_achat, id_produit ON ACHETER
FOR EACH ROW
WHEN NOT EXISTS (
    SELECT 1
    FROM ACHAT a
    JOIN CONTIENT c ON c.id_liste = a.id_liste
    WHERE a.id_achat = NEW.id_achat
      AND c.id_produit = NEW.id_produit
)
BEGIN
    SELECT RAISE(ABORT,
        'Le produit doit appartenir a la liste associee a cet achat');
END;

-- Conserver la ligne de liste si elle est presente dans l'historique.
CREATE TRIGGER IF NOT EXISTS proteger_ligne_liste_historique
BEFORE DELETE ON CONTIENT
FOR EACH ROW
WHEN EXISTS (
    SELECT 1
    FROM ACHAT a
    JOIN ACHETER ac ON ac.id_achat = a.id_achat
    WHERE a.id_liste = OLD.id_liste
      AND ac.id_produit = OLD.id_produit
)
BEGIN
    SELECT RAISE(ABORT,
        'Impossible de retirer un produit present dans l historique des achats');
END;

-- Mise a jour de la date de modification d'une liste.
CREATE TRIGGER IF NOT EXISTS maj_date_modification_liste
AFTER UPDATE OF nom_liste, statut_liste ON LISTE_COURSES
FOR EACH ROW
BEGIN
    UPDATE LISTE_COURSES
    SET date_modification = date('now', 'localtime')
    WHERE id_liste = NEW.id_liste;
END;

CREATE TRIGGER IF NOT EXISTS maj_date_modification_apres_ajout_produit
AFTER INSERT ON CONTIENT
FOR EACH ROW
BEGIN
    UPDATE LISTE_COURSES
    SET date_modification = date('now', 'localtime')
    WHERE id_liste = NEW.id_liste;
END;

CREATE TRIGGER IF NOT EXISTS maj_date_modification_apres_modification_produit
AFTER UPDATE ON CONTIENT
FOR EACH ROW
BEGIN
    UPDATE LISTE_COURSES
    SET date_modification = date('now', 'localtime')
    WHERE id_liste = NEW.id_liste;
END;

CREATE TRIGGER IF NOT EXISTS maj_date_modification_apres_suppression_produit
AFTER DELETE ON CONTIENT
FOR EACH ROW
BEGIN
    UPDATE LISTE_COURSES
    SET date_modification = date('now', 'localtime')
    WHERE id_liste = OLD.id_liste;
END;

-- IMPORTANT : SQLite ne permet pas de verifier simplement, a la fin
-- d'une transaction, qu'un ACHAT contient au moins une ligne ACHETER.
-- L'application devra verifier ce point avant de valider la transaction.

-- ============================================================
-- PROTECTION DES LISTES TERMINEES ET ARCHIVEES
-- Seules les listes en cours peuvent etre modifiees.
-- ============================================================

-- Interdire l'ajout d'un produit dans une liste non modifiable.
CREATE TRIGGER IF NOT EXISTS proteger_ajout_produit_liste
BEFORE INSERT ON CONTIENT
FOR EACH ROW
WHEN NOT EXISTS (
    SELECT 1
    FROM LISTE_COURSES
    WHERE id_liste = NEW.id_liste
      AND statut_liste = 'en_cours'
)
BEGIN
    SELECT RAISE(ABORT,
        'Impossible de modifier une liste terminee ou archivee');
END;

-- Interdire la modification d'un produit dans une liste non modifiable.
CREATE TRIGGER IF NOT EXISTS proteger_modification_produit_liste
BEFORE UPDATE ON CONTIENT
FOR EACH ROW
WHEN
    NOT EXISTS (
        SELECT 1
        FROM LISTE_COURSES
        WHERE id_liste = OLD.id_liste
          AND statut_liste = 'en_cours'
    )
    OR
    NOT EXISTS (
        SELECT 1
        FROM LISTE_COURSES
        WHERE id_liste = NEW.id_liste
          AND statut_liste = 'en_cours'
    )
BEGIN
    SELECT RAISE(ABORT,
        'Impossible de modifier une liste terminee ou archivee');
END;

-- Interdire la suppression d'un produit dans une liste non modifiable.
CREATE TRIGGER IF NOT EXISTS proteger_suppression_produit_liste
BEFORE DELETE ON CONTIENT
FOR EACH ROW
WHEN NOT EXISTS (
    SELECT 1
    FROM LISTE_COURSES
    WHERE id_liste = OLD.id_liste
      AND statut_liste = 'en_cours'
)
BEGIN
    SELECT RAISE(ABORT,
        'Impossible de modifier une liste terminee ou archivee');
END;
