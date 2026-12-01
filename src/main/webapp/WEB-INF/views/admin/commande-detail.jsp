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
    StatutCommande s = c.getStatut();

    StatutCommande[] suivants =
            s == StatutCommande.EN_ATTENTE
                    ? new StatutCommande[]{StatutCommande.CONFIRMEE, StatutCommande.ANNULEE}
                    : s == StatutCommande.CONFIRMEE
                    ? new StatutCommande[]{StatutCommande.EXPEDIEE, StatutCommande.ANNULEE}
                    : s == StatutCommande.EXPEDIEE
                    ? new StatutCommande[]{StatutCommande.LIVREE}
                    : new StatutCommande[0];

    String flash = (String) session.getAttribute("flash");
    session.removeAttribute("flash");
%>

<!DOCTYPE html>
<html lang="fr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>Détail commande</title>

    <link rel="stylesheet" href="<%=cp%>/css/admin.css">

    <style>
        .detail { max-width: 950px; margin: 35px auto; padding: 0 22px; }

        .detail-top {
            display: flex; align-items: center; justify-content: space-between;
            gap: 12px; flex-wrap: wrap; margin: 22px 0 6px;
        }
        .detail-top h1 { font-size: 28px; }

        .detail-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 18px; margin: 18px 0;
        }

        .panel {
            background: #fff; border: 1px solid var(--line); border-radius: 12px;
            padding: 22px; margin: 18px 0;
            box-shadow: 0 1px 2px rgba(15, 23, 42, .05);
        }
        .detail-grid .panel { margin: 0; }

        .panel h2 {
            font-size: 14px; text-transform: uppercase; letter-spacing: 1px;
            color: var(--muted); margin-bottom: 14px; padding-bottom: 10px;
            border-bottom: 1px solid var(--line);
        }

        .info { display: grid; grid-template-columns: 80px 1fr; gap: 10px 14px; }
        .info dt { color: var(--muted); font-size: 14px; }
        .info dd { font-weight: 600; word-break: break-word; }

        .detail-table { width: 100%; border-collapse: collapse; }
        .detail-table th, .detail-table td {
            text-align: left; padding: 12px; border-bottom: 1px solid #eee;
        }
        .detail-table th {
            font-size: 12px; text-transform: uppercase; letter-spacing: .8px;
            color: var(--muted); background: #f8fafc;
        }
        .detail-table tbody tr:hover { background: #f8fafc; }
        .detail-table .num { text-align: right; white-space: nowrap; }

        .total-box {
            display: flex; justify-content: flex-end; align-items: baseline;
            gap: 12px; margin-top: 16px; padding-top: 16px;
            border-top: 2px solid var(--line); color: var(--muted);
        }
        .total-box strong { font-size: 24px; color: var(--ink); }

        .btn {
            display: inline-block; padding: 9px 16px; border-radius: 6px;
            background: #263b65; color: #fff; text-decoration: none;
            border: 0; cursor: pointer; font-size: 14px; font-weight: 600;
        }
        .btn:hover { background: #1c2d4d; }
        .btn-ghost { background: #fff; color: var(--ink); border: 1px solid var(--line); }
        .btn-ghost:hover { background: #f3f4f6; }

        .status {
            display: inline-block; padding: 6px 14px; border-radius: 999px;
            font-size: 13px; font-weight: 700;
        }
        .st-EN_ATTENTE { background: #fef3c7; color: #b45309; }
        .st-CONFIRMEE  { background: #dbeafe; color: #1d4ed8; }
        .st-EXPEDIEE   { background: #ede9fe; color: #6d28d9; }
        .st-LIVREE     { background: #dcfce7; color: #15803d; }
        .st-ANNULEE    { background: #fee2e2; color: #b91c1c; }

        .status-form { display: flex; gap: 10px; flex-wrap: wrap; }
        .status-form select {
            flex: 1; min-width: 160px; padding: 9px 12px;
            border: 1px solid var(--line); border-radius: 6px;
            font-size: 14px; background: #fff;
        }

        .flash {
            padding: 12px 16px; background: #eef8ee; border-radius: 8px;
            margin: 14px 0; font-size: 14px;
        }
        .muted { color: var(--muted); }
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

    <a class="btn btn-ghost" href="<%=cp%>/admin/commandes">
        ← Retour aux commandes
    </a>

    <div class="detail-top">
        <h1>Commande #<%=c.getId()%></h1>
        <span class="status st-<%=c.getStatut().name()%>">
            <%=esc(c.getStatut().getLibelle())%>
        </span>
    </div>

    <% if (flash != null) { %>
    <div class="flash"><%=esc(flash)%></div>
    <% } %>

    <div class="detail-grid">

        <!-- Informations client -->
        <section class="panel">
            <h2>Informations</h2>
            <dl class="info">
                <dt>Client</dt>
                <dd><%=esc(c.getUtilisateur().getPrenom())%> <%=esc(c.getUtilisateur().getNom())%></dd>

                <dt>Email</dt>
                <dd><%=esc(c.getUtilisateur().getEmail())%></dd>

                <dt>Date</dt>
                <dd><%=c.getDateCmd().format(java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy 'à' HH:mm"))%></dd>
            </dl>
        </section>

        <!-- Changer le statut -->
        <section class="panel">
            <h2>Statut de la commande</h2>

            <% if (suivants.length == 0) { %>
            <p class="muted">
                Cette commande est <%=esc(c.getStatut().getLibelle().toLowerCase())%> :
                son statut ne peut plus être modifié.
            </p>
            <% } else { %>
            <form class="status-form" method="post" action="<%=cp%>/admin/commandes">
                <input type="hidden" name="action" value="statut">
                <input type="hidden" name="id" value="<%=c.getId()%>">
                <input type="hidden" name="retour" value="detail">

                <select name="statut">
                    <% for (StatutCommande n : suivants) { %>
                    <option value="<%=n.name()%>"><%=esc(n.getLibelle())%></option>
                    <% } %>
                </select>

                <button class="btn" type="submit">Mettre à jour</button>
            </form>
            <% } %>
        </section>

    </div>

    <!-- Articles -->
    <section class="panel">
        <h2>Articles commandés</h2>

        <div style="overflow-x:auto">
            <table class="detail-table">
                <thead>
                <tr>
                    <th>Article</th>
                    <th class="num">Prix unitaire</th>
                    <th class="num">Quantité</th>
                    <th class="num">Sous-total</th>
                </tr>
                </thead>
                <tbody>
                <% for (LigneDeCommande l : c.getLignes()) { %>
                <tr>
                    <td>
                        <b><%=esc(l.getArticle().getNom())%></b>
                        <br><small class="muted"><%=esc(l.getArticle().getMarque())%></small>
                    </td>
                    <td class="num"><%=String.format(java.util.Locale.FRANCE, "%,.2f", l.getPrixUnitaire())%> DH</td>
                    <td class="num"><%=l.getQuantite()%></td>
                    <td class="num"><%=String.format(java.util.Locale.FRANCE, "%,.2f", l.getSousTotal())%> DH</td>
                </tr>
                <% } %>
                </tbody>
            </table>
        </div>

        <div class="total-box">
            Total
            <strong><%=String.format(java.util.Locale.FRANCE, "%,.2f", c.getTotal())%> DH</strong>
        </div>
    </section>

</main>

</body>
</html>