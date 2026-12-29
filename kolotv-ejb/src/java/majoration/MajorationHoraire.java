package majoration;

import java.sql.*;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import utilitaire.UtilDB;

/**
 * Classe pour gérer les majorations horaires par jour de la semaine
 * Une majoration est appliquée sur les chiffres d'affaires dans des intervalles de temps spécifiques
 */
public class MajorationHoraire {
    
    private String id;
    private int jourSemaine; // 1=Lundi, 2=Mardi, ..., 7=Dimanche
    private String heureDebut; // Format: HH:mm
    private String heureFin; // Format: HH:mm
    private double tauxMajoration; // Taux en pourcentage (ex: 10.00 pour 10%)
    private int actif; // 1=Actif, 0=Inactif
    private Timestamp dateCreation;
    private Timestamp dateModification;

    // Constructeurs
    public MajorationHoraire() {
        this.tauxMajoration = 10.00; // Taux par défaut de 10%
        this.actif = 1;
    }

    public MajorationHoraire(int jourSemaine, String heureDebut, String heureFin) {
        this();
        this.jourSemaine = jourSemaine;
        this.heureDebut = heureDebut;
        this.heureFin = heureFin;
    }

    public MajorationHoraire(int jourSemaine, String heureDebut, String heureFin, double tauxMajoration) {
        this(jourSemaine, heureDebut, heureFin);
        this.tauxMajoration = tauxMajoration;
    }

    // Getters et Setters
    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public int getJourSemaine() {
        return jourSemaine;
    }

    public void setJourSemaine(int jourSemaine) {
        this.jourSemaine = jourSemaine;
    }

    public String getHeureDebut() {
        return heureDebut;
    }

    public void setHeureDebut(String heureDebut) {
        this.heureDebut = heureDebut;
    }

    public String getHeureFin() {
        return heureFin;
    }

    public void setHeureFin(String heureFin) {
        this.heureFin = heureFin;
    }

    public double getTauxMajoration() {
        return tauxMajoration;
    }

    public void setTauxMajoration(double tauxMajoration) {
        this.tauxMajoration = tauxMajoration;
    }

    public int getActif() {
        return actif;
    }

    public void setActif(int actif) {
        this.actif = actif;
    }

    public Timestamp getDateCreation() {
        return dateCreation;
    }

    public void setDateCreation(Timestamp dateCreation) {
        this.dateCreation = dateCreation;
    }

    public Timestamp getDateModification() {
        return dateModification;
    }

    public void setDateModification(Timestamp dateModification) {
        this.dateModification = dateModification;
    }

    /**
     * Récupérer toutes les majorations actives pour un jour de la semaine donné
     * @param jourSemaine Le jour de la semaine (1-7)
     * @param c Connexion à la base de données
     * @return Tableau de MajorationHoraire
     */
    public static MajorationHoraire[] getMajorationsParJour(int jourSemaine, Connection c) throws Exception {
        String sql = "SELECT * FROM majoration_horaire WHERE jour_semaine = ? AND actif = 1 ORDER BY heure_debut";
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            ps = c.prepareStatement(sql);
            ps.setInt(1, jourSemaine);
            rs = ps.executeQuery();
            
            java.util.List<MajorationHoraire> liste = new java.util.ArrayList<>();
            while (rs.next()) {
                MajorationHoraire mh = new MajorationHoraire();
                mh.setId(rs.getString("id"));
                mh.setJourSemaine(rs.getInt("jour_semaine"));
                mh.setHeureDebut(rs.getString("heure_debut"));
                mh.setHeureFin(rs.getString("heure_fin"));
                mh.setTauxMajoration(rs.getDouble("taux_majoration"));
                mh.setActif(rs.getInt("actif"));
                mh.setDateCreation(rs.getTimestamp("date_creation"));
                mh.setDateModification(rs.getTimestamp("date_modification"));
                liste.add(mh);
            }
            return liste.toArray(new MajorationHoraire[0]);
        } finally {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
        }
    }

    /**
     * Récupérer toutes les majorations actives pour une date donnée
     * @param date La date au format dd/MM/yyyy
     * @param c Connexion à la base de données
     * @return Tableau de MajorationHoraire
     */
    public static MajorationHoraire[] getMajorationsParDate(String date, Connection c) throws Exception {
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
        LocalDate localDate = LocalDate.parse(date, formatter);
        
        // Convertir DayOfWeek (MONDAY=1, SUNDAY=7) en notre format
        int jourSemaine = localDate.getDayOfWeek().getValue();
        
        return getMajorationsParJour(jourSemaine, c);
    }

    /**
     * Vérifier si une heure est dans l'intervalle de majoration
     * @param heure L'heure à vérifier (format HH:mm ou LocalTime)
     * @return true si l'heure est dans l'intervalle
     */
    public boolean isHeureInIntervalle(String heure) {
        try {
            LocalTime heureCheck = LocalTime.parse(heure, DateTimeFormatter.ofPattern("HH:mm"));
            return isHeureInIntervalle(heureCheck);
        } catch (Exception e) {
            return false;
        }
    }

    public boolean isHeureInIntervalle(LocalTime heure) {
        try {
            LocalTime debut = LocalTime.parse(this.heureDebut, DateTimeFormatter.ofPattern("HH:mm"));
            LocalTime fin = LocalTime.parse(this.heureFin, DateTimeFormatter.ofPattern("HH:mm"));
            
            // L'heure est dans l'intervalle si elle est >= debut ET < fin
            return (heure.equals(debut) || heure.isAfter(debut)) && heure.isBefore(fin);
        } catch (Exception e) {
            return false;
        }
    }

    /**
     * Vérifier si une tranche horaire chevauche cet intervalle de majoration
     * @param trancheDebut Début de la tranche
     * @param trancheFin Fin de la tranche
     * @return true si la tranche chevauche l'intervalle de majoration
     */
    public boolean chevaucheIntervalle(LocalTime trancheDebut, LocalTime trancheFin) {
        try {
            LocalTime debut = LocalTime.parse(this.heureDebut, DateTimeFormatter.ofPattern("HH:mm"));
            LocalTime fin = LocalTime.parse(this.heureFin, DateTimeFormatter.ofPattern("HH:mm"));
            
            // La tranche chevauche l'intervalle si :
            // - Elle commence avant la fin de l'intervalle ET
            // - Elle se termine après le début de l'intervalle
            return trancheDebut.isBefore(fin) && trancheFin.isAfter(debut);
        } catch (Exception e) {
            return false;
        }
    }

    /**
     * Calculer le montant avec majoration
     * @param montantOriginal Le montant original
     * @return Le montant majoré
     */
    public double appliquerMajoration(double montantOriginal) {
        if (this.actif == 1) {
            return montantOriginal * (1 + (this.tauxMajoration / 100.0));
        }
        return montantOriginal;
    }

    /**
     * Calculer la partie de la majoration seulement
     * @param montantOriginal Le montant original
     * @return Le montant de la majoration
     */
    public double calculerMajoration(double montantOriginal) {
        if (this.actif == 1) {
            return montantOriginal * (this.tauxMajoration / 100.0);
        }
        return 0;
    }

    @Override
    public String toString() {
        return "MajorationHoraire{" +
                "id='" + id + '\'' +
                ", jourSemaine=" + jourSemaine +
                ", heureDebut='" + heureDebut + '\'' +
                ", heureFin='" + heureFin + '\'' +
                ", tauxMajoration=" + tauxMajoration +
                ", actif=" + actif +
                '}';
    }

    /**
     * Méthode pour tester la récupération des majorations
     */
    public static void main(String[] args) {
        Connection c = null;
        try {
            c = new UtilDB().GetConn();
            
            // Test pour lundi (jour 1)
            System.out.println("=== Majorations pour Lundi ===");
            MajorationHoraire[] majorationsLundi = getMajorationsParJour(1, c);
            for (MajorationHoraire mh : majorationsLundi) {
                System.out.println(mh);
            }
            
            // Test pour une date spécifique
            System.out.println("\n=== Majorations pour 05/02/2026 ===");
            MajorationHoraire[] majorationsDate = getMajorationsParDate("05/02/2026", c);
            for (MajorationHoraire mh : majorationsDate) {
                System.out.println(mh);
            }
            
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try {
                if (c != null) c.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}
