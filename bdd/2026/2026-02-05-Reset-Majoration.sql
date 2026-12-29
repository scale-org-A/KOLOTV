-- Script pour réinitialiser les majorations horaires
-- Date: 2026-02-05
-- Description: Supprime toutes les majorations existantes et réinsère les valeurs par défaut

-- Supprimer toutes les majorations existantes
DELETE FROM majoration_horaire;

-- Réinitialiser la séquence (optionnel)
-- DROP SEQUENCE seq_majoration_horaire;
-- CREATE SEQUENCE seq_majoration_horaire START WITH 1 INCREMENT BY 1;

-- Réinsérer les majorations par défaut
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

-- Vérification
SELECT 
    CASE jour_semaine
        WHEN 1 THEN 'Lundi'
        WHEN 2 THEN 'Mardi'
        WHEN 3 THEN 'Mercredi'
        WHEN 4 THEN 'Jeudi'
        WHEN 5 THEN 'Vendredi'
        WHEN 6 THEN 'Samedi'
        WHEN 7 THEN 'Dimanche'
    END as jour,
    heure_debut,
    heure_fin,
    taux_majoration || '%' as taux
FROM majoration_horaire 
WHERE actif = 1
ORDER BY jour_semaine, heure_debut;
