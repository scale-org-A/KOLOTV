-- Script de création de la table de majoration horaire
-- Date: 2026-02-05
-- Description: Gestion des majorations de 10% pour des intervalles horaires par jour de la semaine

-- Création de la table majoration_horaire
CREATE TABLE majoration_horaire (
    id VARCHAR2(50) PRIMARY KEY,
    jour_semaine NUMBER(1) NOT NULL, -- 1=Lundi, 2=Mardi, ..., 7=Dimanche
    heure_debut VARCHAR2(5) NOT NULL, -- Format: HH:MM (ex: 06:00)
    heure_fin VARCHAR2(5) NOT NULL, -- Format: HH:MM (ex: 07:00)
    taux_majoration NUMBER(5,2) DEFAULT 10.00, -- Taux de majoration en pourcentage (10.00 = 10%)
    actif NUMBER(1) DEFAULT 1, -- 1=Actif, 0=Inactif
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_modification TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Création de la séquence pour l'ID
CREATE SEQUENCE seq_majoration_horaire START WITH 1 INCREMENT BY 1;

-- Commentaires sur les colonnes
COMMENT ON TABLE majoration_horaire IS 'Table de gestion des majorations horaires par jour de la semaine';
COMMENT ON COLUMN majoration_horaire.jour_semaine IS '1=Lundi, 2=Mardi, 3=Mercredi, 4=Jeudi, 5=Vendredi, 6=Samedi, 7=Dimanche';
COMMENT ON COLUMN majoration_horaire.taux_majoration IS 'Taux de majoration en pourcentage (ex: 10.00 pour 10%)';

-- Création d'un index pour améliorer les performances
CREATE INDEX idx_majoration_jour ON majoration_horaire(jour_semaine, actif);

-- Insertion de données d'exemple
-- Tous les lundis: 6h-7h et 16h-19h
INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 1, '06:00', '07:00', 10.00, 1);

INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 1, '16:00', '19:00', 10.00, 1);

-- Tous les mardis: 6h-7h et 16h-19h
INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 2, '06:00', '07:00', 10.00, 1);

INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 2, '16:00', '19:00', 10.00, 1);

-- Tous les mercredis: 6h-7h et 16h-19h
INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 3, '06:00', '07:00', 10.00, 1);

INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 3, '16:00', '19:00', 10.00, 1);

-- Tous les jeudis: 6h-7h et 16h-19h
INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 4, '06:00', '07:00', 10.00, 1);

INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 4, '16:00', '19:00', 10.00, 1);

-- Tous les vendredis: 6h-7h et 16h-19h
INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 5, '06:00', '07:00', 10.00, 1);

INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 5, '16:00', '19:00', 10.00, 1);

-- Tous les samedis: 6h-7h et 16h-19h
INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 6, '06:00', '07:00', 10.00, 1);

INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 6, '16:00', '19:00', 10.00, 1);

-- Tous les dimanches: 6h-7h et 16h-19h
INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 7, '06:00', '07:00', 10.00, 1);

INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 7, '16:00', '19:00', 10.00, 1);

COMMIT;

-- Vérification des données insérées
SELECT * FROM majoration_horaire ORDER BY jour_semaine, heure_debut;
