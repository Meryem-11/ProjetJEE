
<%@ page contentType="text/html;charset=UTF-8" language="java"
         import="com.gestion.model.*" %>

<%!
    private String esc(Object v) {
        if (v == null) return "";

        return v.toString()
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<%
    String cp = request.getContextPath();

    Commande c = (Commande) request.getAttribute("commandeDetail");
%>

<!DOCTYPE html>
<html lang="fr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>Détail commande</title>

    <link rel="stylesheet" href="<%=cp%>/css/admin.css">

    <style>
        .detail {
            max-width: 950px;
            margin: 35px auto;
            padding: 0 22px;
        }

        .panel {
            background: white;
            border-radius: 12px;
            padding: 22px;
            margin: 18px 0;
        }

        .detail-table {
            width: 100%;
            border-collapse: collapse;
        }

        .detail-table th,
        .detail-table td {
            text-align: left;
            padding: 12px;
            border-bottom: 1px solid #eee;
        }

        .btn {
            display: inline-block;
            padding: 9px 14px;
            border-radius: 6px;
            background: #263b65;
            color: white;
            text-decoration: none;
            border: 0;
            cursor: pointer;
        }

        .status {
            padding: 5px 10px;
            border-radius: 20px;
            background: #eef2ff;
        }
    </style>
</head>

<body class="admin">

<header class="admin-header">

    <span class="admin-logo">
        PC<b>STORE</b>
    </span>

    <a class="admin-logout" href="<%=cp%>/logout">
        Déconnexion
    </a>

</header>

<main class="detail">

    <a class="btn" href="<%=cp%>/admin/commandes">
        ← Retour aux commandes
    </a>

    <h1>Commande #<%=c.getId()%></h1>

    <!-- Informations generales -->
    <section class="panel">

        <h2>Informations générales</h2>

        <p>
            <b>Client :</b>
            <%=esc(c.getUtilisateur().getPrenom())%>
            <%=esc(c.getUtilisateur().getNom())%>
        </p>

        <p>
            <b>Email :</b>
            <%=esc(c.getUtilisateur().getEmail())%>
        </p>

        <p>
            <b>Date :</b>
            <%=esc(c.getDateCmd())%>
        </p>

        <p>
            <b>Statut :</b>
            <span class="status">
                <%=esc(c.getStatut())%>
            </span>
        </p>

    </section>

    <!-- Liste des articles de la commande -->
    <section class="panel">

        <h2>Articles commandés</h2>

        <div style="overflow-x:auto">

            <table class="detail-table">

                <thead>
                <tr>
                    <th>Article</th>
                    <th>Prix unitaire</th>
                    <th>Quantité</th>
                    <th>Sous-total</th>
                </tr>
                </thead>

                <tbody>

                <% for (LigneDeCommande l : c.getLignes()) { %>

                <tr>

                    <td>
                        <%=esc(l.getArticle().getNom())%>
                        -
                        <%=esc(l.getArticle().getMarque())%>
                    </td>

                    <td>
                        <%=String.format(
                                java.util.Locale.FRANCE,
                                "%.2f",
                                l.getPrixUnitaire()
                        )%> DH
                    </td>

                    <td>
                        <%=l.getQuantite()%>
                    </td>

                    <td>
                        <%=String.format(
                                java.util.Locale.FRANCE,
                                "%.2f",
                                l.getSousTotal()
                        )%> DH
                    </td>

                </tr>

                <% } %>

                </tbody>

            </table>

        </div>

        <h3 style="text-align:right">
            Total :
            <%=String.format(
                    java.util.Locale.FRANCE,
                    "%.2f",
                    c.getTotal()
            )%> DH
        </h3>

    </section>

</main>

</body>
</html>
