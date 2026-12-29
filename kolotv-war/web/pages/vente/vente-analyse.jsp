<%--
    Document   : as-commande-analyse
    Created on : 30 d�c. 2016, 04:57:15
    Author     : Joe
--%>
<%@page import="vente.VenteDetailsLib"%>
<%@page import="utilitaire.*"%>
<%@page import="affichage.*"%>
<%@page import="java.util.Calendar"%>
<%@ page import="support.Support" %>
<%@ page import="produits.CategorieIngredient" %>
<%@ page import="bean.CGenUtil" %>
<%@ page import="java.util.LinkedHashMap" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.TreeMap" %>
<%@ page import="java.text.DecimalFormat" %>

<%
try{
    VenteDetailsLib mvt = new VenteDetailsLib();
    String nomTable = "VENTE_DETAILS_CPL_2_VISEE";
    mvt.setNomTable(nomTable);

    String listeCrt[] = {"idProduitLib","daty","idSupport","idCategorie"};
    String listeInt[] = {"daty"};
    String[] pourcentage = {};
    String[] colGr = {"idProduitLib"};
    String[] colGrCol = {"idDeviseLib"};
    //String somDefaut[] = {"qte", "puTotal", "puRevient"};
    String somDefaut[] = {"qte", "puTotal"};

    PageRechercheGroupe pr = new PageRechercheGroupe(mvt, request, listeCrt, listeInt, 3, colGr, somDefaut, pourcentage, colGr.length , somDefaut.length);
    pr.setUtilisateur((user.UserEJB) session.getValue("u"));
    pr.setLien((String) session.getValue("lien"));
    String apreswhere = "";
    String debutSem=Utilitaire.formatterDaty(Utilitaire.getDebutSemaine(Utilitaire.dateDuJourSql())) ;
    Calendar calendar = Calendar.getInstance();
    int month = calendar.get(Calendar.MONTH) + 1; // January is 0
    int year = calendar.get(Calendar.YEAR);
    String dateDebut = String.format("01/%02d/%04d", month, year);
    String dateFin = Utilitaire.dateDuJour();

    if(request.getParameter("daty1")==null&&request.getParameter("daty2")==null)
    apreswhere= "and daty >= TO_DATE('"+dateDebut+"','DD/MM/YYYY') and daty <= TO_DATE('"+dateFin+"','DD/MM/YYYY')";

    String order = "";
    if(request.getParameter("order")!=null && request.getParameter("order").compareToIgnoreCase("")!=0){
        order+= (" "+ request.getParameter("order"));
    }
    String[] grouper = new String[1];
    if(request.getParameter("grouper")!=null && request.getParameter("grouper").compareToIgnoreCase("")!=0){
        grouper[0]=request.getParameter("grouper");
        pr.setColGroupeDefaut(grouper);
    }
    pr.setOrdre(order);
    pr.setAWhere(apreswhere);
    Liste [] listes = new Liste[2];
    Support support = new Support();
    listes[0] = new Liste("idSupport",support,"val","id");
    CategorieIngredient cat = new CategorieIngredient();
    listes[1] = new Liste("idCategorie",cat,"val","id");
    pr.getFormu().changerEnChamp(listes);
    pr.getFormu().getChamp("daty1").setDefaut(dateDebut);
    pr.getFormu().getChamp("daty2").setDefaut(dateFin);
    pr.getFormu().getChamp("daty1").setLibelle("Date Min");
    pr.getFormu().getChamp("daty2").setLibelle("Date max");
    pr.getFormu().getChamp("idCategorie").setLibelle("Type de service");
    pr.getFormu().getChamp("idSupport").setLibelle("Support");
    pr.getFormu().getChamp("idProduitLib").setLibelle("Nom de service");
    pr.getFormu().getChamp("idProduitLib").setVisible(false);

    pr.setNpp(500);
    pr.setApres("vente/vente-analyse.jsp");
    pr.creerObjetPageCroise(colGrCol,pr.getLien()+"?but=");
%>
<script>
    function changerDesignation() {
        document.analyse.submit();
    }
    $(document).ready(function() {
        $('.box table:not(#tableMensuel) tr').each(function() {
            $(this).find('td:last, th:last').hide();
        });
    });
    function alignTableCells() {
        const tables = document.querySelectorAll('.box table:not(#tableMensuel)');
        tables.forEach(function(table) {
            const tbody = table.querySelector('tbody');
            if (!tbody) return;

            const rows = tbody.querySelectorAll('tr');
            rows.forEach((row) => {
                const cells = row.querySelectorAll('td');
                if (cells.length > 0) {
                    cells[0].style.textAlign = 'center';
                    cells[0].style.verticalAlign = 'middle';
                }
                if (cells.length > 1) {
                    cells[1].style.textAlign = 'right';
                }
            });
        });
    }
    document.addEventListener('DOMContentLoaded', alignTableCells);
</script>
<div class="content-wrapper">
    <section class="content-header">
        <h1>Analyse de rentabilit&eacute; de service de diffusion</h1>
    </section>
    <section class="content">
        <form action="<%=pr.getLien()%>?but=vente/vente-analyse.jsp" method="post" name="analyse" id="analyse">
            <%out.println(pr.getFormu().getHtmlEnsemble());%>
        </form>
        <ul>
            <li>La premi&egrave;re ligne correspond &agrave; la quantit&eacute;</li>
            <li>La 2&egrave;me ligne correspond au montant total</li>
        </ul>
           <%
            String lienTableau[] = {};
            pr.getTableau().setLien(lienTableau);
            pr.getTableau().setColonneLien(somDefaut);%>
        <br>
        <%
            out.println(pr.getTableau().getHtml());
            out.println(pr.getBasPage());
        %>

        <%-- ============ DETAIL MENSUEL DU CHIFFRE D'AFFAIRES ============ --%>
        <%
            // --- Recuperer les memes filtres que le tableau principal ---
            VenteDetailsLib searchMois = new VenteDetailsLib();
            searchMois.setNomTable("VENTE_DETAILS_CPL_2_VISEE");

            // Construire la clause WHERE identique au filtre principal
            String awMois = "";

            // Filtre par dates
            String dateDebMois = dateDebut;
            String dateFinMois = dateFin;
            if(request.getParameter("daty1") != null && !request.getParameter("daty1").isEmpty()){
                dateDebMois = request.getParameter("daty1");
            }
            if(request.getParameter("daty2") != null && !request.getParameter("daty2").isEmpty()){
                dateFinMois = request.getParameter("daty2");
            }
            awMois += " AND daty >= TO_DATE('" + dateDebMois + "','DD/MM/YYYY') AND daty <= TO_DATE('" + dateFinMois + "','DD/MM/YYYY')";

            // Filtre par support
            if(request.getParameter("idSupport") != null && !request.getParameter("idSupport").isEmpty() && !request.getParameter("idSupport").equals("%")){
                awMois += " AND idSupport = '" + request.getParameter("idSupport") + "'";
            }
            // Filtre par categorie
            if(request.getParameter("idCategorie") != null && !request.getParameter("idCategorie").isEmpty() && !request.getParameter("idCategorie").equals("%")){
                awMois += " AND idCategorie = '" + request.getParameter("idCategorie") + "'";
            }
            // Filtre par produit
            if(request.getParameter("idProduitLib") != null && !request.getParameter("idProduitLib").isEmpty() && !request.getParameter("idProduitLib").equals("%")){
                awMois += " AND idProduitLib LIKE '%" + request.getParameter("idProduitLib") + "%'";
            }

            VenteDetailsLib[] dataMois = (VenteDetailsLib[]) CGenUtil.rechercher(searchMois, null, null, null, awMois);

            // --- Determiner la plage de mois a afficher ---
            // Parser les dates de filtre pour connaitre les mois de debut et fin
            // Format attendu: DD/MM/YYYY
            String[] partsDeb = dateDebMois.split("/");
            int moisDebut = Integer.parseInt(partsDeb[1]);
            int anneeDebut = Integer.parseInt(partsDeb[2]);

            String[] partsFin = dateFinMois.split("/");
            int moisFin = Integer.parseInt(partsFin[1]);
            int anneeFin = Integer.parseInt(partsFin[2]);

            // Construire la liste ordonnee des cles mois (YYYY-MM)
            java.util.List<String> listeMois = new java.util.ArrayList<String>();
            int aTemp = anneeDebut;
            int mTemp = moisDebut;
            while(aTemp < anneeFin || (aTemp == anneeFin && mTemp <= moisFin)){
                String cleMois = String.format("%04d-%02d", aTemp, mTemp);
                listeMois.add(cleMois);
                mTemp++;
                if(mTemp > 12){ mTemp = 1; aTemp++; }
            }

            // --- Grouper les donnees: service -> mois -> somme puTotal ---
            // LinkedHashMap pour conserver l'ordre d'insertion des services
            Map<String, Map<String, Double>> dataParMois = new LinkedHashMap<String, Map<String, Double>>();
            // Aussi garder les quantites: service -> mois -> somme qte
            Map<String, Map<String, Double>> qteParMois = new LinkedHashMap<String, Map<String, Double>>();

            String[] nomsMois = {"", "Janvier", "F\u00e9vrier", "Mars", "Avril", "Mai", "Juin",
                                 "Juillet", "Ao\u00fbt", "Septembre", "Octobre", "Novembre", "D\u00e9cembre"};

            for(int i = 0; i < dataMois.length; i++){
                VenteDetailsLib item = dataMois[i];
                String serviceName = item.getIdProduitLib();
                if(serviceName == null || serviceName.trim().isEmpty()) serviceName = "(Sans nom)";

                java.sql.Date datyItem = item.getDaty();
                if(datyItem == null) continue;

                Calendar calItem = Calendar.getInstance();
                calItem.setTime(datyItem);
                int moisItem = calItem.get(Calendar.MONTH) + 1;
                int anneeItem = calItem.get(Calendar.YEAR);
                String cleMoisItem = String.format("%04d-%02d", anneeItem, moisItem);

                // puTotal
                if(!dataParMois.containsKey(serviceName)){
                    dataParMois.put(serviceName, new LinkedHashMap<String, Double>());
                }
                Map<String, Double> moisMap = dataParMois.get(serviceName);
                double ancienVal = moisMap.containsKey(cleMoisItem) ? moisMap.get(cleMoisItem) : 0.0;
                moisMap.put(cleMoisItem, ancienVal + item.getPuTotal());

                // qte
                if(!qteParMois.containsKey(serviceName)){
                    qteParMois.put(serviceName, new LinkedHashMap<String, Double>());
                }
                Map<String, Double> qteMoisMap = qteParMois.get(serviceName);
                double ancienQte = qteMoisMap.containsKey(cleMoisItem) ? qteMoisMap.get(cleMoisItem) : 0.0;
                qteMoisMap.put(cleMoisItem, ancienQte + item.getQte());
            }

            DecimalFormat df = new DecimalFormat("#,##0.00");
            DecimalFormat dfQte = new DecimalFormat("#,##0");
        %>

        <br>
        <h3 style="margin-top: 20px;">D&eacute;tail mensuel du chiffre d'affaires</h3>
        <ul>
            <li>La premi&egrave;re ligne correspond &agrave; la quantit&eacute;</li>
            <li>La 2&egrave;me ligne correspond au montant total (chiffre d'affaires)</li>
        </ul>
        <div class="box" style="overflow-x: auto;">
            <table class="table table-bordered table-striped table-hover" id="tableMensuel">
                <thead>
                    <tr style="background-color: #3c8dbc; color: white;">
                        <th style="text-align: center; vertical-align: middle;">Service</th>
                        <%
                            for(int m = 0; m < listeMois.size(); m++){
                                String cle = listeMois.get(m);
                                int moisAff = Integer.parseInt(cle.split("-")[1]);
                                int anneeAff = Integer.parseInt(cle.split("-")[0]);
                        %>
                        <th style="text-align: center; white-space: nowrap;"><%= nomsMois[moisAff] %> <%= anneeAff %></th>
                        <%  } %>
                        <th style="text-align: center; background-color: #2c6fa0; color: white;">TOTAL</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        // Totaux par mois (pour la ligne de somme en bas)
                        Map<String, Double> totalMoisCA = new LinkedHashMap<String, Double>();
                        Map<String, Double> totalMoisQte = new LinkedHashMap<String, Double>();
                        double grandTotalCA = 0.0;
                        double grandTotalQte = 0.0;

                        for(Map.Entry<String, Map<String, Double>> entry : dataParMois.entrySet()){
                            String service = entry.getKey();
                            Map<String, Double> caParMois = entry.getValue();
                            Map<String, Double> qteSvc = qteParMois.get(service);

                            double totalSvcCA = 0.0;
                            double totalSvcQte = 0.0;
                    %>
                    <tr>
                        <td rowspan="2" style="text-align: left; vertical-align: middle; font-weight: bold;"><%= service %></td>
                        <%-- Ligne quantite --%>
                        <%
                            for(int m = 0; m < listeMois.size(); m++){
                                String cle = listeMois.get(m);
                                double qteVal = (qteSvc != null && qteSvc.containsKey(cle)) ? qteSvc.get(cle) : 0.0;
                                totalSvcQte += qteVal;
                                // Accumuler total mois
                                double ancTotQte = totalMoisQte.containsKey(cle) ? totalMoisQte.get(cle) : 0.0;
                                totalMoisQte.put(cle, ancTotQte + qteVal);
                        %>
                        <td style="text-align: right;"><%= qteVal > 0 ? dfQte.format(qteVal) : "" %></td>
                        <%  } %>
                        <td style="text-align: right; font-weight: bold; background-color: #f5f5f5;"><%= totalSvcQte > 0 ? dfQte.format(totalSvcQte) : "" %></td>
                    </tr>
                    <tr>
                        <%-- Ligne chiffre d'affaires --%>
                        <%
                            for(int m = 0; m < listeMois.size(); m++){
                                String cle = listeMois.get(m);
                                double caVal = caParMois.containsKey(cle) ? caParMois.get(cle) : 0.0;
                                totalSvcCA += caVal;
                                // Accumuler total mois
                                double ancTotCA = totalMoisCA.containsKey(cle) ? totalMoisCA.get(cle) : 0.0;
                                totalMoisCA.put(cle, ancTotCA + caVal);
                        %>
                        <td style="text-align: right;"><%= caVal > 0 ? df.format(caVal) : "" %></td>
                        <%  } %>
                        <td style="text-align: right; font-weight: bold; background-color: #f5f5f5;"><%= totalSvcCA > 0 ? df.format(totalSvcCA) : "" %></td>
                    </tr>
                    <%
                            grandTotalCA += totalSvcCA;
                            grandTotalQte += totalSvcQte;
                        }
                    %>
                </tbody>
                <tfoot>
                    <%-- Ligne total quantites --%>
                    <tr style="background-color: #dff0d8; font-weight: bold;">
                        <td rowspan="2" style="text-align: center; vertical-align: middle;">TOTAL</td>
                        <%
                            for(int m = 0; m < listeMois.size(); m++){
                                String cle = listeMois.get(m);
                                double tQte = totalMoisQte.containsKey(cle) ? totalMoisQte.get(cle) : 0.0;
                        %>
                        <td style="text-align: right;"><%= tQte > 0 ? dfQte.format(tQte) : "" %></td>
                        <%  } %>
                        <td style="text-align: right; background-color: #c8e6c9;"><%= grandTotalQte > 0 ? dfQte.format(grandTotalQte) : "" %></td>
                    </tr>
                    <%-- Ligne total CA --%>
                    <tr style="background-color: #dff0d8; font-weight: bold;">
                        <%
                            for(int m = 0; m < listeMois.size(); m++){
                                String cle = listeMois.get(m);
                                double tCA = totalMoisCA.containsKey(cle) ? totalMoisCA.get(cle) : 0.0;
                        %>
                        <td style="text-align: right;"><%= tCA > 0 ? df.format(tCA) : "" %></td>
                        <%  } %>
                        <td style="text-align: right; background-color: #c8e6c9;"><%= grandTotalCA > 0 ? df.format(grandTotalCA) : "" %></td>
                    </tr>
                </tfoot>
            </table>
        </div>

    </section>
</div>
<%
    }catch(Exception e){
        e.printStackTrace();
    }
%>
