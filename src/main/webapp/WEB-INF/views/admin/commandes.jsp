
<%@ page contentType="text/html;charset=UTF-8" language="java"
         import="java.util.*,com.gestion.model.*" %>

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

    List<Commande> commandes =
            (List<Commande>) request.getAttribute("commandes");

    String flash = (String) session.getAttribute("flash");
    session.removeAttribute("flash");
%>

<!DOCTYPE html>
<html lang="fr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>Gestion des commandes</title>

    <link rel="stylesheet" href="<%=cp%>/css/admin.css">

    <style>
        .orders-wrap {
            max-width: 1200px;
            margin: 35px auto;
            padding: 0 22px;
        }

        .orders-top {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 15px;
            flex-wrap: wrap;
        }

        .orders-table {
            width: 100%;
            border-collapse: collapse;
            background: #fff;
            margin-top: 22px;
            border-radius: 12px;
            overflow: hidden;
        }

        .orders-table th,
        .orders-table td {
            padding: 14px 12px;
            text-align: left;
            border-bottom: 1px solid #e8eaf0;
        }

        .orders-table th {
            background: #f4f6fa;
        }

        .status {
            display: inline-block;
            padding: 5px 10px;
            border-radius: 20px;
            background: #eef2ff;
            font-size: 12px;
            font-weight: 700;
        }

        .actions {
            display: flex;
            gap: 7px;
            flex-wrap: wrap;
        }

        .actions a,
        .actions button,
        .back {
            border: 0;
            border-radius: 6px;
            padding: 8px 10px;
            text-decoration: none;
            cursor: pointer;
            background: #263b65;
            color: white;
            font-size: 12px;
        }

        .actions .delete {
            background: #b42318;
        }

        .flash {
            padding: 12px;
            background: #eef8ee;
            border-radius: 8px;
            margin: 15px 0;
        }

        .empty {
            text-align: center;
            padding: 35px;
            background: #fff;
            border-radius: 10px;
            margin-top: 20px;
        }
    </style>
</head>

<body class="admin">

<header class="admin-header">
    <span class="admin-logo">PC<b>STORE</b></span>

    <div class="admin-right">
        <a class="admin-logout" href="<%=cp%>/admin">
            Tableau de bord
        </a>
    </div>
</header>

<main class="orders-wrap">

    <div class="orders-top">
        <div>
            <span class="admin-tag">ESPACE ADMINISTRATION</span>

            <h1>Gestion des commandes</h1>

            <p>
                Consultez et gérez les commandes passées par les clients.
            </p>
        </div>

        <a class="back" href="<%=cp%>/admin">
            Retour
        </a>
    </div>

    <% if (flash != null) { %>
    <div class="flash">
        <%=esc(flash)%>
    </div>
    <% } %>

    <% if (commandes == null || commandes.isEmpty()) { %>

    <div class="empty">
        Aucune commande enregistrée pour le moment.
    </div>

    <% } else { %>

    <div style="overflow-x:auto">

        <table class="orders-table">

            <thead>
            <tr>
                <th>Référence</th>
                <th>Client</th>
                <th>Date</th>
                <th>Total</th>
                <th>Statut</th>
                <th>Actions</th>
            </tr>
            </thead>

            <tbody>

            <% for (Commande c : commandes) { %>

            <tr>

                <td>
                    #<%=c.getId()%>
                </td>

                <td>
                    <%=esc(c.getUtilisateur().getPrenom())%>
                    <%=esc(c.getUtilisateur().getNom())%>
                    <br>
                    <small>
                        <%=esc(c.getUtilisateur().getEmail())%>
                    </small>
                </td>

                <td>
                    <%=esc(c.getDateCmd())%>
                </td>

                <td>
                    <%=String.format(
                            java.util.Locale.FRANCE,
                            "%.2f",
                            c.getTotal()
                    )%> DH
                </td>

                <td>
                            <span class="status">
                                <%=esc(c.getStatut())%>
                            </span>
                </td>

                <td>

                    <div class="actions">

                        <!-- Consulter les details -->
                        <a href="<%=cp%>/admin/commandes?id=<%=c.getId()%>">
                            Détails
                        </a>

                        <!-- Modifier le statut -->
                        <% if (c.getStatut() != StatutCommande.LIVREE
                                && c.getStatut() != StatutCommande.ANNULEE) { %>

                        <form method="post"
                              action="<%=cp%>/admin/commandes">

                            <input type="hidden"
                                   name="action"
                                   value="statut">

                            <input type="hidden"
                                   name="id"
                                   value="<%=c.getId()%>">

                            <select name="statut">

                                <% if (c.getStatut() == StatutCommande.EN_ATTENTE) { %>
                                <option value="CONFIRMEE">CONFIRMEE</option>
                                <option value="ANNULEE">ANNULEE</option>

                                <% } else if (c.getStatut() == StatutCommande.CONFIRMEE) { %>
                                <option value="EXPEDIEE">EXPEDIEE</option>
                                <option value="ANNULEE">ANNULEE</option>

                                <% } else if (c.getStatut() == StatutCommande.EXPEDIEE) { %>
                                <option value="LIVREE">LIVREE</option>
                                <% } %>

                            </select>

                            <button type="submit">
                                Mettre à jour
                            </button>

                        </form>

                        <% } %>

                        <!-- Supprimer la commande -->
                        <form method="post"
                              action="<%=cp%>/admin/commandes"
                              onsubmit="return confirm('Supprimer définitivement la commande #<%=c.getId()%> ?')">

                            <input type="hidden"
                                   name="action"
                                   value="supprimer">

                            <input type="hidden"
                                   name="id"
                                   value="<%=c.getId()%>">

                            <button class="delete" type="submit">
                                Supprimer
                            </button>

                        </form>

                    </div>

                </td>

            </tr>

            <% } %>

            </tbody>

        </table>

    </div>

    <% } %>

</main>

</body>
</html>
