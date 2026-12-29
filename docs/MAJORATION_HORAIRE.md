# Fonctionnalité de Majoration Horaire

## Description
Cette fonctionnalité permet d'appliquer une majoration automatique de 10% sur les chiffres d'affaires qui se trouvent dans des intervalles de temps spécifiques, configurables par jour de la semaine.

## Installation

### 1. Créer la table dans la base de données
Exécutez le script SQL suivant :
```
bdd/2026/2026-02-05-Majoration-Horaire.sql
```

Ce script va :
- Créer la table `majoration_horaire`
- Créer la séquence `seq_majoration_horaire`
- Insérer des données d'exemple (6h-7h et 16h-19h pour tous les jours)

### 2. Structure de la table

| Colonne | Type | Description |
|---------|------|-------------|
| id | VARCHAR2(50) | Identifiant unique (format: MAJH000001) |
| jour_semaine | NUMBER(1) | Jour de la semaine (1=Lundi, 2=Mardi, ..., 7=Dimanche) |
| heure_debut | VARCHAR2(5) | Heure de début (format HH:MM, ex: 06:00) |
| heure_fin | VARCHAR2(5) | Heure de fin (format HH:MM, ex: 07:00) |
| taux_majoration | NUMBER(5,2) | Taux de majoration en % (ex: 10.00 pour 10%) |
| actif | NUMBER(1) | État (1=Actif, 0=Inactif) |
| date_creation | TIMESTAMP | Date de création |
| date_modification | TIMESTAMP | Date de dernière modification |

## Utilisation

### Configuration des intervalles de majoration

#### Ajouter un nouvel intervalle de majoration
```sql
INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 1, '18:00', '20:00', 10.00, 1);
```

#### Modifier un taux de majoration existant
```sql
UPDATE majoration_horaire 
SET taux_majoration = 15.00, 
    date_modification = CURRENT_TIMESTAMP
WHERE id = 'MAJH000001';
```

#### Désactiver une majoration
```sql
UPDATE majoration_horaire 
SET actif = 0, 
    date_modification = CURRENT_TIMESTAMP
WHERE id = 'MAJH000001';
```

#### Consulter toutes les majorations actives
```sql
SELECT * FROM majoration_horaire 
WHERE actif = 1 
ORDER BY jour_semaine, heure_debut;
```

### Affichage dans l'interface

Dans la page **Chiffre d'Affaires TTC par Tranche Horaire**, les montants avec majoration sont affichés :
- En **rouge** au lieu de vert
- Avec une **flèche vers le haut (⬆)** pour indiquer la majoration
- Une légende explicative est affichée au-dessus du calendrier

## Architecture technique

### Classes Java

#### 1. MajorationHoraire.java
Localisation : `kolotv-ejb/src/java/majoration/MajorationHoraire.java`

Méthodes principales :
- `getMajorationsParJour(int jourSemaine, Connection c)` : Récupère les majorations pour un jour
- `getMajorationsParDate(String date, Connection c)` : Récupère les majorations pour une date
- `isHeureInIntervalle(LocalTime heure)` : Vérifie si une heure est dans l'intervalle
- `chevaucheIntervalle(LocalTime debut, LocalTime fin)` : Vérifie si une tranche chevauche l'intervalle
- `appliquerMajoration(double montant)` : Applique la majoration sur un montant

#### 2. EtatChiffreAffaire.java (Modifié)
Localisation : `kolotv-ejb/src/java/reservation/EtatChiffreAffaire.java`

Nouvelles fonctionnalités :
- Chargement automatique des majorations pour chaque date de la période
- Calcul des montants avec majoration dans `calculerTotaux()`
- Méthode `getTauxMajoration()` pour obtenir le taux à appliquer
- Méthode `hasMinorationForTime()` pour vérifier si une majoration existe

### Pages JSP

#### chiffre-affaire-calendrier.jsp (Modifié)
Localisation : `kolotv-war/web/pages/reservation/chiffre-affaire-calendrier.jsp`

Modifications :
- Import de `majoration.MajorationHoraire`
- Style CSS pour les montants majorés (classe `.majore`)
- Détection et affichage visuel des majorations
- Légende explicative

## Exemples de configuration

### Exemple 1 : Prime Time TV
Majoration de 15% de 18h à 22h tous les jours de la semaine
```sql
-- Lundi à Vendredi
INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
SELECT 'MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 
       LEVEL, '18:00', '22:00', 15.00, 1
FROM DUAL
CONNECT BY LEVEL <= 5;
```

### Exemple 2 : Week-end
Majoration de 20% toute la journée le samedi et dimanche
```sql
-- Samedi et Dimanche
INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 6, '00:00', '23:59', 20.00, 1);

INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 7, '00:00', '23:59', 20.00, 1);
```

### Exemple 3 : Heures creuses
Réduction de -5% de 2h à 6h (taux négatif)
```sql
-- Tous les jours
INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif)
SELECT 'MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), 
       LEVEL, '02:00', '06:00', -5.00, 1
FROM DUAL
CONNECT BY LEVEL <= 7;
```

## Calcul de la majoration

### Principe
1. Pour chaque réservation, le système calcule le montant proportionnel dans chaque tranche horaire
2. Si la tranche horaire correspond à un intervalle de majoration actif pour ce jour :
   - Le montant est multiplié par (1 + taux/100)
   - Exemple : 1000 Ar avec 10% → 1000 × 1.10 = 1100 Ar
3. Les totaux par jour et par semaine incluent automatiquement les majorations

### Chevauchements
Si une diffusion chevauche plusieurs tranches dont certaines avec majoration :
- Chaque partie proportionnelle reçoit sa propre majoration
- Une diffusion de 30min de 6h30 à 7h00 avec majoration 10% sur 6h-7h sera entièrement majorée
- Une diffusion de 1h de 6h30 à 7h30 avec majoration sur 6h-7h aura 50% majoré, 50% normal

## Maintenance

### Vérifier les majorations appliquées
```sql
SELECT 
    jour_semaine,
    heure_debut,
    heure_fin,
    taux_majoration,
    CASE jour_semaine
        WHEN 1 THEN 'Lundi'
        WHEN 2 THEN 'Mardi'
        WHEN 3 THEN 'Mercredi'
        WHEN 4 THEN 'Jeudi'
        WHEN 5 THEN 'Vendredi'
        WHEN 6 THEN 'Samedi'
        WHEN 7 THEN 'Dimanche'
    END as jour_nom
FROM majoration_horaire
WHERE actif = 1
ORDER BY jour_semaine, heure_debut;
```

### Supprimer toutes les majorations
```sql
DELETE FROM majoration_horaire;
COMMIT;
```

## Notes importantes

1. **Format des heures** : Toujours utiliser le format HH:MM (ex: 06:00, 16:00, 23:59)
2. **Jour de la semaine** : 1=Lundi, 7=Dimanche (norme ISO 8601)
3. **Taux négatif** : Possible pour des réductions (ex: -5 pour -5%)
4. **Chevauchements** : Si plusieurs majorations se chevauchent, seule la première trouvée est appliquée
5. **Performance** : Les majorations sont chargées une seule fois au début du calcul

## Support

Pour toute question ou problème, contacter l'équipe de développement.

---
*Dernière mise à jour : 05/02/2026*
