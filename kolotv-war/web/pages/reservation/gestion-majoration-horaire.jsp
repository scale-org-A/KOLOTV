<%--
  Page: Gestion des majorations horaires
  Description: Affiche, modifie et supprime les intervalles de majoration par jour de la semaine
--%>
<%@ page import="majoration.MajorationHoraire" %>
<%@ page import="utilitaire.UtilDB" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.util.*" %>

<style>
.majoration-container {
  padding: 20px;
}

.majoration-table {
  width: 100%;
  border-collapse: collapse;
  background-color: white;
  box-shadow: 0 2px 10px rgba(0,0,0,0.1);
  border-radius: 8px;
  overflow: hidden;
}

.majoration-table th {
  background-color: #003695;
  color: white;
  padding: 12px 8px;
  text-align: center;
  font-weight: bold;
  font-size: 14px;
}

.majoration-table td {
  border: 1px solid #e0e0e0;
  padding: 8px;
  text-align: center;
  vertical-align: top;
}

.majoration-table tr:nth-child(even) {
  background-color: #f9f9f9;
}

.majoration-item {
  background-color: #e3f2fd;
  border-radius: 5px;
  padding: 8px;
  margin: 5px 0;
  position: relative;
  border-left: 4px solid #1565c0;
}

.majoration-item .taux {
  font-weight: bold;
  color: #1565c0;
  font-size: 16px;
}

.majoration-item .horaire {
  font-size: 12px;
  color: #555;
  margin-top: 3px;
}

.majoration-item .actions {
  margin-top: 8px;
}

.majoration-item .btn-sm {
  padding: 3px 8px;
  font-size: 11px;
  margin: 2px;
}

.btn-edit {
  background-color: #ff9800;
  border-color: #ff9800;
  color: white;
}

.btn-edit:hover {
  background-color: #f57c00;
  border-color: #f57c00;
  color: white;
}

.btn-delete {
  background-color: #f44336;
  border-color: #f44336;
  color: white;
}

.btn-delete:hover {
  background-color: #d32f2f;
  border-color: #d32f2f;
  color: white;
}

.no-majoration {
  color: #9e9e9e;
  font-style: italic;
  font-size: 12px;
}

.add-form {
  background-color: #fff;
  padding: 20px;
  border-radius: 8px;
  box-shadow: 0 2px 10px rgba(0,0,0,0.1);
  margin-bottom: 20px;
}

.add-form h4 {
  margin-bottom: 15px;
  color: #003695;
}

.form-row {
  display: flex;
  flex-wrap: wrap;
  gap: 15px;
  align-items: flex-end;
}

.form-group-inline {
  flex: 1;
  min-width: 120px;
}

.form-group-inline label {
  display: block;
  margin-bottom: 5px;
  font-weight: bold;
  font-size: 13px;
}

.message-success {
  background-color: #c8e6c9;
  color: #2e7d32;
  padding: 10px 15px;
  border-radius: 5px;
  margin-bottom: 15px;
}

.message-error {
  background-color: #ffcdd2;
  color: #c62828;
  padding: 10px 15px;
  border-radius: 5px;
  margin-bottom: 15px;
}

/* Modal d'édition */
.modal-edit .modal-content {
  border-radius: 10px;
}

.modal-edit .modal-header {
  background-color: #003695;
  color: white;
  border-radius: 10px 10px 0 0;
}

.modal-edit .modal-header .close {
  color: white;
  opacity: 1;
}
</style>

<%
  try {
    String lien = (String) session.getValue("lien");
    user.UserEJB u = (user.UserEJB) session.getValue("u");
    
    Connection c = null;
    String message = "";
    String messageType = "";
    
    // Traitement des actions
    String action = request.getParameter("action");
    
    try {
      c = new UtilDB().GetConn();
      
      // Action: Ajouter
      if ("add".equals(action)) {
        String jourSemaine = request.getParameter("jourSemaine");
        String heureDebut = request.getParameter("heureDebut");
        String heureFin = request.getParameter("heureFin");
        String tauxStr = request.getParameter("taux");
        
        if (jourSemaine != null && heureDebut != null && heureFin != null && tauxStr != null) {
          double taux = Double.parseDouble(tauxStr);
          String sql = "INSERT INTO majoration_horaire (id, jour_semaine, heure_debut, heure_fin, taux_majoration, actif) " +
                       "VALUES ('MAJH' || LPAD(seq_majoration_horaire.NEXTVAL, 6, '0'), ?, ?, ?, ?, 1)";
          java.sql.PreparedStatement ps = c.prepareStatement(sql);
          ps.setInt(1, Integer.parseInt(jourSemaine));
          ps.setString(2, heureDebut);
          ps.setString(3, heureFin);
          ps.setDouble(4, taux);
          ps.executeUpdate();
          ps.close();
          c.commit();
          message = "Majoration ajoutée avec succès !";
          messageType = "success";
        }
      }
      
      // Action: Modifier
      if ("edit".equals(action)) {
        String id = request.getParameter("id");
        String heureDebut = request.getParameter("heureDebut");
        String heureFin = request.getParameter("heureFin");
        String tauxStr = request.getParameter("taux");
        
        if (id != null && heureDebut != null && heureFin != null && tauxStr != null) {
          double taux = Double.parseDouble(tauxStr);
          String sql = "UPDATE majoration_horaire SET heure_debut = ?, heure_fin = ?, taux_majoration = ?, date_modification = CURRENT_TIMESTAMP WHERE id = ?";
          java.sql.PreparedStatement ps = c.prepareStatement(sql);
          ps.setString(1, heureDebut);
          ps.setString(2, heureFin);
          ps.setDouble(3, taux);
          ps.setString(4, id);
          ps.executeUpdate();
          ps.close();
          c.commit();
          message = "Majoration modifiée avec succès !";
          messageType = "success";
        }
      }
      
      // Action: Supprimer
      if ("delete".equals(action)) {
        String id = request.getParameter("id");
        if (id != null) {
          String sql = "DELETE FROM majoration_horaire WHERE id = ?";
          java.sql.PreparedStatement ps = c.prepareStatement(sql);
          ps.setString(1, id);
          ps.executeUpdate();
          ps.close();
          c.commit();
          message = "Majoration supprimée avec succès !";
          messageType = "success";
        }
      }
      
      // Récupérer toutes les majorations par jour
      String[] joursNom = {"", "Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi", "Dimanche"};
      HashMap<Integer, List<MajorationHoraire>> majorationsParJour = new HashMap<>();
      
      for (int i = 1; i <= 7; i++) {
        MajorationHoraire[] majorations = MajorationHoraire.getMajorationsParJour(i, c);
        List<MajorationHoraire> liste = new ArrayList<>();
        for (MajorationHoraire mh : majorations) {
          liste.add(mh);
        }
        majorationsParJour.put(i, liste);
      }
      
      // Trouver le nombre max de majorations pour déterminer le nombre de lignes
      int maxMajorations = 0;
      for (int i = 1; i <= 7; i++) {
        if (majorationsParJour.get(i).size() > maxMajorations) {
          maxMajorations = majorationsParJour.get(i).size();
        }
      }
      if (maxMajorations == 0) maxMajorations = 1;
%>

<div class="content-wrapper">
  <section class="content-header" style="display: flex; justify-content: space-between; align-items: center;">
    <h1><i class="fa fa-clock-o"></i>&nbsp;&nbsp;&nbsp; Gestion des Majorations Horaires</h1>
    <a href="<%=lien%>?but=reservation/chiffre-affaire-calendrier.jsp" class="btn btn-default">
      <i class="fa fa-arrow-left"></i> Retour au Chiffre d'Affaires
    </a>
  </section>

  <section class="content majoration-container">
    
    <% if (!message.isEmpty()) { %>
    <div class="message-<%=messageType%>">
      <i class="fa fa-<%=messageType.equals("success") ? "check-circle" : "exclamation-circle"%>"></i>
      <%=message%>
    </div>
    <% } %>
    
    <!-- Formulaire d'ajout -->
    <div class="add-form">
      <h4><i class="fa fa-plus-circle"></i> Ajouter une majoration</h4>
      <form action="<%=lien%>" method="GET">
        <input type="hidden" name="but" value="reservation/gestion-majoration-horaire.jsp">
        <input type="hidden" name="action" value="add">
        <div class="form-row">
          <div class="form-group-inline">
            <label>Jour de la semaine</label>
            <select name="jourSemaine" class="form-control" required>
              <option value="1">Lundi</option>
              <option value="2">Mardi</option>
              <option value="3">Mercredi</option>
              <option value="4">Jeudi</option>
              <option value="5">Vendredi</option>
              <option value="6">Samedi</option>
              <option value="7">Dimanche</option>
            </select>
          </div>
          <div class="form-group-inline">
            <label>Heure début</label>
            <input type="time" name="heureDebut" class="form-control" required>
          </div>
          <div class="form-group-inline">
            <label>Heure fin</label>
            <input type="time" name="heureFin" class="form-control" required>
          </div>
          <div class="form-group-inline">
            <label>Taux (%)</label>
            <input type="number" name="taux" class="form-control" value="10" step="0.01" min="0" max="100" required>
          </div>
          <div class="form-group-inline">
            <button type="submit" class="btn btn-primary">
              <i class="fa fa-plus"></i> Ajouter
            </button>
          </div>
        </div>
      </form>
    </div>
    
    <!-- Tableau des majorations -->
    <table class="majoration-table">
      <thead>
        <tr>
          <% for (int j = 1; j <= 7; j++) { %>
          <th><%=joursNom[j]%></th>
          <% } %>
        </tr>
      </thead>
      <tbody>
        <% for (int ligne = 0; ligne < maxMajorations; ligne++) { %>
        <tr>
          <% for (int j = 1; j <= 7; j++) { 
            List<MajorationHoraire> listeMaj = majorationsParJour.get(j);
            if (ligne < listeMaj.size()) {
              MajorationHoraire mh = listeMaj.get(ligne);
          %>
          <td>
            <div class="majoration-item">
              <div class="taux">+<%=mh.getTauxMajoration()%>%</div>
              <div class="horaire"><%=mh.getHeureDebut()%> - <%=mh.getHeureFin()%></div>
              <div class="actions">
                <button type="button" class="btn btn-sm btn-edit" 
                        data-toggle="modal" data-target="#editModal"
                        data-id="<%=mh.getId()%>" 
                        data-debut="<%=mh.getHeureDebut()%>" 
                        data-fin="<%=mh.getHeureFin()%>" 
                        data-taux="<%=mh.getTauxMajoration()%>">
                  <i class="fa fa-edit"></i>
                </button>
                <a href="<%=lien%>?but=reservation/gestion-majoration-horaire.jsp&action=delete&id=<%=mh.getId()%>" 
                   class="btn btn-sm btn-delete"
                   onclick="return confirm('Voulez-vous vraiment supprimer cette majoration ?')">
                  <i class="fa fa-trash"></i>
                </a>
              </div>
            </div>
          </td>
          <% } else { %>
          <td>
            <span class="no-majoration">-</span>
          </td>
          <% } } %>
        </tr>
        <% } %>
      </tbody>
    </table>
    
  </section>
</div>

<!-- Modal d'édition -->
<div class="modal fade modal-edit" id="editModal" tabindex="-1" role="dialog">
  <div class="modal-dialog modal-sm" role="document">
    <div class="modal-content">
      <div class="modal-header">
        <button type="button" class="close" data-dismiss="modal" aria-label="Close">
          <span aria-hidden="true">&times;</span>
        </button>
        <h4 class="modal-title"><i class="fa fa-edit"></i> Modifier la majoration</h4>
      </div>
      <form action="<%=lien%>" method="GET">
        <div class="modal-body">
          <input type="hidden" name="but" value="reservation/gestion-majoration-horaire.jsp">
          <input type="hidden" name="action" value="edit">
          <input type="hidden" name="id" id="editId">
          
          <div class="form-group">
            <label>Heure début</label>
            <input type="time" name="heureDebut" id="editHeureDebut" class="form-control" required>
          </div>
          <div class="form-group">
            <label>Heure fin</label>
            <input type="time" name="heureFin" id="editHeureFin" class="form-control" required>
          </div>
          <div class="form-group">
            <label>Taux (%)</label>
            <input type="number" name="taux" id="editTaux" class="form-control" step="0.01" min="0" max="100" required>
          </div>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn btn-default" data-dismiss="modal">Annuler</button>
          <button type="submit" class="btn btn-primary">Enregistrer</button>
        </div>
      </form>
    </div>
  </div>
</div>

<script>
$(document).ready(function() {
  // Quand le modal s'ouvre, remplir les champs avec les données du bouton
  $('#editModal').on('show.bs.modal', function (event) {
    var button = $(event.relatedTarget);
    var id = button.data('id');
    var debut = button.data('debut');
    var fin = button.data('fin');
    var taux = button.data('taux');
    
    var modal = $(this);
    modal.find('#editId').val(id);
    modal.find('#editHeureDebut').val(debut);
    modal.find('#editHeureFin').val(fin);
    modal.find('#editTaux').val(taux);
  });
});
</script>

<%
    } finally {
      if (c != null) c.close();
    }
  } catch (Exception e) {
    e.printStackTrace();
    out.println("<div class='alert alert-danger'>Erreur: " + e.getMessage() + "</div>");
  }
%>
